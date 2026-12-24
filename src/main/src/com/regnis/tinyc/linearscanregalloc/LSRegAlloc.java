package com.regnis.tinyc.linearscanregalloc;

import com.regnis.tinyc.*;
import com.regnis.tinyc.ast.*;
import com.regnis.tinyc.ir.*;
import com.regnis.tinyc.ir.cfg.*;

import java.util.*;
import java.util.function.*;
import java.util.stream.*;

import org.jetbrains.annotations.*;

/**
 * @author Thomas Singer
 */
public final class LSRegAlloc {

	static final String MEM_VAR_ADDRESS = "memVarAddr";

	static boolean debug = false;

	@NotNull
	public static IRFunction process(@NotNull IRFunction function, @NotNull LSArchitecture architecture) {
		final X86Registers x86Registers = architecture instanceof LSArchitecture.X86_64 x86_64 ? x86_64.getRegisters() : null;
		final int registeredCount = architecture.registerCount();
		final LSCallingConventionProvider callingConventionProvider = architecture.getCallingConventionProvider();
		final Type pointerIntType = architecture.getPointerIntType();
		final boolean hasStackSlotsForRegisterVars = x86Registers != null;
		final int spillHelperRegister = architecture.spillHelperRegister();

		return process(function, x86Registers, hasStackSlotsForRegisterVars, spillHelperRegister, registeredCount, callingConventionProvider, pointerIntType);
	}

	@NotNull
	public static IRFunction process(@NotNull IRFunction function, @Nullable X86Registers x86Registers, boolean hasStackSlotsForRegisterVars, int spillHelperRegister, int registerCount, @NotNull LSCallingConventionProvider callingConventionProvider, @NotNull Type pointerIntType) {
		Utils.assertTrue(Utils.isInInterval(spillHelperRegister, 0, registerCount - 1));
		Utils.assertTrue(x86Registers != null || (spillHelperRegister & 1) == 0);

		final var preprocessorResult = LSPreprocessor.process(function, callingConventionProvider, x86Registers, hasStackSlotsForRegisterVars, pointerIntType);
		IRVarInfos varInfos = preprocessorResult.first();
		final List<IRInstruction> instructions = preprocessorResult.second();
		final ControlFlowGraph cfg = CfgGenerator.create(function.name(), instructions);
		final VarLiveness liveness = DetectVarLiveness.process(cfg, function.varInfos().cantBeRegister());
		final List<BasicBlock> blocks = cfg.blocks();

		if (debug) {
			LSIntervalFactory.printInstructions(instructions);
		}

		final Type z8PointerIntType = x86Registers != null ? null : pointerIntType;
		final LSInstructionBehavior.Supplier behaviorSupplier = x86Registers != null ? new LSInstructionBehavior.X86BehaviorSupplier(x86Registers) : instruction -> List.of();
		final LSIntervalFactory intervalFactory = new LSIntervalFactory(varInfos, callingConventionProvider, registerCount, z8PointerIntType, behaviorSupplier);
		intervalFactory.handleBlocks(blocks, liveness);
		final Map<String, LSIntervalFactory.Indices> blockToIndex = intervalFactory.getBlockToIndex();
		final List<LSIntervalFactory.Indices> blockBoundaries = intervalFactory.getBlockIndices();
		final List<IRInstruction> instructions2 = intervalFactory.getInstructions();

		if (debug) {
			intervalFactory.debugPrint(function.name());
		}

		final LSAlgorithmLogger logger = debug ? new LSAlgorithmLoggerImpl(blockBoundaries) : LSAlgorithmLogger.DUMMY;

		Map<IRVar, LSInterval> varToInterval = null;
		if (!containsNonRegisterVars(varInfos, instructions2)) {
			varToInterval = LSAlgorithm.perform(intervalFactory.getVarIntervals(), intervalFactory.getFixedIntervals(), registerCount, z8PointerIntType, logger);
		}
		IRVar spillHelper = null;
		if (varToInterval == null || containsSpills(varToInterval) || needsSpillHelperForStackArguments(varToInterval)) {
			final IRLocalVarFactory tempVarFactory = new IRLocalVarFactory(varInfos, pointerIntType);
			spillHelper = tempVarFactory.createPointerVar(MEM_VAR_ADDRESS)
					.asRegister(spillHelperRegister);
			varInfos = tempVarFactory.createVarInfos();

			final List<LSInterval> fixedIntervals = new ArrayList<>(intervalFactory.getFixedIntervals());
			getFixedIntervalsWithBlockedSpillRegister(spillHelperRegister, 2 * instructions2.size(), z8PointerIntType, fixedIntervals);

			varToInterval = LSAlgorithm.perform(intervalFactory.getVarIntervals(), fixedIntervals, registerCount, z8PointerIntType, logger);
		}

		if (debug) {
			intervalFactory.debugPrint(function.name());
		}

		final LSRegAlloc regAlloc = new LSRegAlloc(varToInterval, registerCount, cfg, blockToIndex, varInfos, z8PointerIntType, spillHelper);
		regAlloc.determineMovesAtBlockEdges(blocks, liveness);
		regAlloc.processStackArguments();
		regAlloc.processInstructions(instructions2);

		if (debug) {
			System.out.println("\n" + function.name() + ":");
			LSIntervalFactory.printInstructions(regAlloc.instructions);
			System.out.println();
		}

		return function.derive(regAlloc.instructions, varInfos);
	}

	private final List<IRInstruction> instructions = new ArrayList<>();
	private final Map<Integer, List<IRMove>> indexToBlockEntryMoves = new HashMap<>();
	private final Map<Integer, List<IRMove>> indexToBlockExitMoves = new HashMap<>();
	private final Map<IRVar, LSInterval> varToInterval;
	private final int registerCount;
	private final ControlFlowGraph cfg;
	private final Map<String, LSIntervalFactory.Indices> blockToIndex;
	private final IRCanBeRegister canBeRegister;
	@Nullable private final Type pointerIntType;
	@Nullable private final IRVar spillHelper;
	private int pos;

	private LSRegAlloc(@NotNull Map<IRVar, LSInterval> varToInterval,
	                   int registerCount,
	                   @NotNull ControlFlowGraph cfg,
	                   @NotNull Map<String, LSIntervalFactory.Indices> blockToIndex,
	                   @NotNull IRCanBeRegister canBeRegister,
	                   @Nullable Type pointerIntType,
	                   @Nullable IRVar spillHelper) {
		this.varToInterval = varToInterval;
		this.registerCount = registerCount;
		this.cfg = cfg;
		this.blockToIndex = blockToIndex;
		this.canBeRegister = canBeRegister;
		this.pointerIntType = pointerIntType;
		this.spillHelper = spillHelper;
	}

	private void processStackArguments() {
		// Arguments which are passed on the stack, but an register has been assigned to them immediately
		// need to load the variable into the register.
		for (Map.Entry<IRVar, LSInterval> entry : varToInterval.entrySet()) {
			final IRVar var = entry.getKey();
			if (var.scope() != VariableScope.parameter) {
				continue;
			}

			final LSInterval interval = entry.getValue();
			if (interval.getFrom() > 0) {
				continue;
			}

			final LSUse nextUse = interval.getUsedNext(0);
			if (nextUse == null || nextUse.pos() == 0) {
				continue;
			}

			final int register = interval.register();
			if (register >= 0) {
				memToReg(var, var.asRegister(register), Location.DUMMY);
			}
		}
	}

	private void processInstructions(List<IRInstruction> instructions) {
		for (IRInstruction instruction : instructions) {
			processMoves();
			processInstruction(instruction);
			pos++;
			processMoves();
			pos++;
		}
	}

	private void processInstruction(IRInstruction instruction) {
		switch (instruction) {
		case IRAddrOf addrOf -> {
			final IRVar source = addrOf.source();
			IRVar target = addrOf.target();
			target = targetExpectReg(target);
			add(createAddrOfCheckRegister(target, source, addrOf.location()));
		}
		case IRBinary binary -> {
			if (binary.op() != IRBinary.Op.Mod) {
				Utils.assertTrue(binary.left().equals(binary.target()));
			}
			final IRVar left = sourceExpectReg(binary.left());
			IRValue right = binary.right();
			final IRVar rightVar = right.var();
			if (rightVar != null) {
				right = new IRValue(sourceExpectReg(rightVar));
			}
			final IRVar target = targetExpectReg(binary.target());
			add(new IRBinary(target, binary.op(), left, right, binary.location()));
		}
		case IRBranch branch -> {
			final IRVar left = sourceExpectReg(branch.left());
			IRValue right = branch.right();
			final IRVar rightVar = right.var();
			if (rightVar != null) {
				right = new IRValue(sourceExpectReg(rightVar));
			}
			add(new IRBranch(branch.op(), left, right, branch.target(), branch.nextLabel()));
		}
		case IRCall call -> {
			IRVar target = call.target();
			if (target != null) {
				target = targetExpectReg(target);
			}
			final List<IRValue> args = new ArrayList<>();
			for (IRValue arg : call.args()) {
				final IRVar var = arg.var();
				Utils.assertTrue(var != null);
				args.add(new IRValue(source(var)));
			}
			add(new IRCall(target, call.type(), call.name(), args, call.location()));
		}
		case IRCast cast -> {
			final IRVar source = sourceExpectReg(cast.source());
			final IRVar target = targetExpectReg(cast.target());
			add(new IRCast(target, source, cast.location()));
		}
		case IRComment ignored -> add(instruction);
		case IRCompare compare -> {
			IRVar target = compare.target();
			target = targetExpectReg(target);
			final IRVar left = sourceExpectReg(compare.left());
			IRValue right = compare.right();
			final IRVar rightVar = right.var();
			if (rightVar != null) {
				right = new IRValue(sourceExpectReg(rightVar));
			}
			add(new IRCompare(target, compare.op(), left, right, compare.location()));
		}
		case IRJump ignored -> add(instruction);
		case IRLabel ignored -> add(instruction);
		case IRMemLoad load -> {
			final IRVar addr = sourceExpectReg(load.addr());
			final IRVar target = targetExpectReg(load.target());
			add(new IRMemLoad(target, addr, load.location()));
		}
		case IRMemStore store -> {
			final IRVar addr = sourceExpectReg(store.addr());
			final IRVar value = sourceExpectReg(store.value());
			add(new IRMemStore(addr, value, store.location()));
		}
		case IRMove move -> {
			IRVar target = move.target();
			final IRValue source = move.source();
			IRVar sourceVar = source.var();
			if (sourceVar != null) {
				target = target(target);
				sourceVar = source(sourceVar);

				final boolean sourceIsReg = sourceVar.scope() == VariableScope.register;
				final boolean targetIsReg = target.scope() == VariableScope.register;
				Utils.assertTrue(sourceIsReg || targetIsReg);

				boolean skip = sourceVar.equals(target);
				if (!skip
				    && sourceIsReg
				    && targetIsReg
				    && sourceVar.index() == target.index()) {
					skip = true;
				}
				if (!skip) {
					move(sourceVar, target, move.location());
				}
			}
			else {
				target = targetExpectReg(target);
				add(new IRMove(target, source.value(), move.location()));
			}
		}
		case IRString string -> {
			final IRVar target = targetExpectReg(string.target());
			add(new IRString(target, string.stringIndex(), string.location()));
		}
		case IRUnary unary -> {
			final IRVar source = sourceExpectReg(unary.source());
			final IRVar target = targetExpectReg(unary.target());
			add(new IRUnary(unary.op(), target, source));
		}
		default -> throw new UnsupportedOperationException(String.valueOf(instruction));
		}
	}

	private void processMoves() {
		processBlockEdgeMoves(indexToBlockEntryMoves.get(pos));

		final List<Pair<IRVar, IRVar>> registerToMemMoves = new ArrayList<>();
		final List<Pair<IRVar, IRVar>> registerToRegisterMoves = new ArrayList<>();
		final List<Pair<IRVar, IRVar>> memToRegisterMoves = new ArrayList<>();
		for (Map.Entry<IRVar, LSInterval> entry : varToInterval.entrySet()) {
			final IRVar var = entry.getKey();
			final LSInterval interval = entry.getValue();
			final Pair<IRVar, IRVar> transition = interval.getTransitionAt(pos, var);
			if (transition != null) {
				final IRVar source = transition.first();
				final IRVar target = transition.second();
				if (source.scope() != VariableScope.register) {
					Utils.assertTrue(target.scope() == VariableScope.register);
					memToRegisterMoves.add(transition);
				}
				else if (target.scope() != VariableScope.register) {
					registerToMemMoves.add(transition);
				}
				else {
					registerToRegisterMoves.add(transition);
				}
			}
		}

		for (Pair<IRVar, IRVar> pair : registerToMemMoves) {
			move(pair.first(), pair.second());
		}
		if (registerToRegisterMoves.size() > 1) {
			throw new UnsupportedOperationException("Multiple register-to-register moves - maybe parallel moves?");
		}
		for (Pair<IRVar, IRVar> pair : registerToRegisterMoves) {
			move(pair.first(), pair.second());
		}
		for (Pair<IRVar, IRVar> pair : memToRegisterMoves) {
			move(pair.first(), pair.second());
		}

		processBlockEdgeMoves(indexToBlockExitMoves.get(pos));
	}

	private void processBlockEdgeMoves(@Nullable List<IRMove> moves) {
		if (moves != null) {
			for (IRMove move : moves) {
				final IRVar sourceVar = move.source().var();
				Utils.assertTrue(sourceVar != null);
				move(sourceVar, move.target());
			}
		}
	}

	private IRVar sourceExpectReg(IRVar source) {
		final IRVar var = convertVar(source, pos, true, false);
		Utils.assertTrue(var.scope() == VariableScope.register, var.name());
		return var;
	}

	private IRVar source(IRVar source) {
		return convertVar(source, pos, true, false);
	}

	private IRVar targetExpectReg(IRVar target) {
		final IRVar var = convertVar(target, pos, false, true);
		Utils.assertTrue(var.scope() == VariableScope.register, var.name());
		return var;
	}

	private IRVar target(IRVar target) {
		return convertVar(target, pos, false, true);
	}

	private IRVar convertVar(IRVar var, int pos, boolean read, boolean write) {
		if (var.scope() == VariableScope.register) {
			return var;
		}

		final LSInterval interval = varToInterval.get(var);
		if (interval == null) {
			return var;
		}

		final LSInterval subInterval = interval.getSubInterval(pos, read, write);
		Utils.assertTrue(subInterval != null);
		final int register = subInterval.register();
		return var.asRegister(register);
	}

	private void add(IRInstruction instruction) {
		instructions.add(instruction);
		if (debug) {
			System.out.println(pos + "\t" + instruction.toString(true));
		}
	}

	private void determineMovesAtBlockEdges(List<BasicBlock> blocks, VarLiveness liveness) {
		for (BasicBlock block : blocks) {
			final List<String> predecessors = block.predecessors();
			final Set<IRVar> liveBefore = liveness.get(block.name).getLiveBefore();
			if (predecessors.isEmpty() || liveBefore.isEmpty()) {
				continue;
			}

			for (String predecessor : predecessors) {
				final BasicBlock predecessorBlock = cfg.get(predecessor);
				determineMovesAtBlockEdge(predecessorBlock, block, liveBefore);
			}
		}
	}

	private void determineMovesAtBlockEdge(BasicBlock predecessor, BasicBlock block, Set<IRVar> liveBefore) {
		final int predecessorEndIndex = blockToIndex.get(predecessor.name).end();
		final int blockIndex = blockToIndex.get(block.name).start();

		final List<LSParallelMove.VarTransfer> transfers = new ArrayList<>();
		for (IRVar var : liveBefore) {
			if (var.scope() == VariableScope.register) {
				continue;
			}

			final LSInterval interval = varToInterval.get(var);
			if (interval == null) {
				Utils.assertTrue(!canBeRegister.canBeRegister(var));
				continue;
			}

			Utils.assertTrue(canBeRegister.canBeRegister(var));
			final Pair<IRVar, IRVar> transition = interval.getTransitionFromTo(predecessorEndIndex, blockIndex, var);
			if (transition != null) {
				final int from = transition.first().scope() == VariableScope.register ? transition.first().index() : -1;
				final int to = transition.second().scope() == VariableScope.register ? transition.second().index() : -1;
				transfers.add(new LSParallelMove.VarTransfer(var, from, to));
			}
		}

		if (transfers.isEmpty()) {
			return;
		}

		transfers.sort((t1, t2) -> {
			final IRVar var1 = t1.var();
			final IRVar var2 = t2.var();
			final Comparator<String> comparator = Comparator.naturalOrder();
			int order = comparator.compare(var1.name(), var2.name());
			if (order == 0) {
				order = t1.var().index() - var2.index();
			}
			return order;
		});

		final List<IRMove> moves = new ArrayList<>();
		LSParallelMove.transfer(transfers, registerCount, pointerIntType, transfer -> {
			final IRVar var = transfer.var();
			final IRVar source = deriveVar(var, transfer.from());
			final IRVar target = deriveVar(var, transfer.to());
			moves.add(new IRMove(target, source));
		});
		if (moves.isEmpty()) {
			return;
		}

		if (block.predecessors().size() > 1) {
			Utils.assertTrue(predecessor.successors().size() == 1);
			indexToBlockExitMoves.put(predecessorEndIndex, moves);
		}
		else {
			indexToBlockEntryMoves.put(blockIndex + 1, moves);
		}
	}

	private void move(IRVar source, IRVar target) {
		move(source, target, Location.DUMMY);
	}

	private void move(IRVar source, IRVar target, Location location) {
		final boolean sourceIsRegister = source.scope() == VariableScope.register;
		final boolean targetIsRegister = target.scope() == VariableScope.register;
		if (sourceIsRegister) {
			if (targetIsRegister) {
				add(new IRMove(target, source, location));
			}
			else {
				regToMem(source, target, location);
			}
		}
		else {
			Utils.assertTrue(targetIsRegister);
			memToReg(source, target, location);
		}
	}

	private void memToReg(IRVar source, IRVar registerTarget, Location location) {
		Utils.assertTrue(spillHelper != null);
		Utils.assertTrue(source.scope() != VariableScope.register);
		Utils.assertTrue(registerTarget.scope() == VariableScope.register);

		add(createAddrOfCheckRegister(spillHelper, source, location));
		add(new IRMemLoad(registerTarget, spillHelper, location));
	}

	private void regToMem(IRVar registerSource, IRVar target, Location location) {
		Utils.assertTrue(spillHelper != null);
		Utils.assertTrue(registerSource.scope() == VariableScope.register);
		Utils.assertTrue(target.scope() != VariableScope.register);

		add(createAddrOfCheckRegister(spillHelper, target, location));
		add(new IRMemStore(spillHelper, registerSource, location));
	}

	private static void getFixedIntervalsWithBlockedSpillRegister(int spillHelperRegister, int maxBlockPos, @Nullable Type z8PointerIntType, List<LSInterval> fixedIntervals) {
		final Set<Integer> fixedRegisters = fixedIntervals.stream()
				.map(LSInterval::register)
				.collect(Collectors.toSet());
		Utils.assertTrue(fixedRegisters.size() == fixedIntervals.size());
		int byteCount = z8PointerIntType != null ? Type.getSize(z8PointerIntType, z8PointerIntType) : 1;
		for (int reg = spillHelperRegister; byteCount-- > 0; reg++) {
			// can happen for unit tests
			if (fixedRegisters.contains(reg)) {
				for (final Iterator<LSInterval> it = fixedIntervals.iterator(); it.hasNext(); ) {
					final LSInterval interval = it.next();
					if (interval.register() == reg) {
						it.remove();
					}
				}
			}
			final LSInterval i = new LSInterval(reg);
			i.add(0, maxBlockPos);
			fixedIntervals.add(i);
		}
	}

	@NotNull
	private static IRAddrOf createAddrOfCheckRegister(IRVar target, IRVar source, Location location) {
		Utils.assertTrue(target.scope() == VariableScope.register);
		Utils.assertTrue(source.scope() != VariableScope.register);
		return new IRAddrOf(target, source, location);
	}

	private static boolean needsSpillHelperForStackArguments(Map<IRVar, LSInterval> intervals) {
		for (Map.Entry<IRVar, LSInterval> entry : intervals.entrySet()) {
			final IRVar var = entry.getKey();
			if (var.scope() != VariableScope.parameter) {
				continue;
			}

			final LSInterval interval = entry.getValue();
			if (interval.getFrom() > 0) {
				continue;
			}

			final LSUse nextUse = interval.getUsedNext(0);
			if (nextUse == null || nextUse.pos() == 0) {
				continue;
			}

			if (interval.register() >= 0) {
				return true;
			}
		}
		return false;
	}

	private static boolean containsSpills(Map<IRVar, LSInterval> intervals) {
		for (LSInterval interval : intervals.values()) {
			if (interval.containsSpill()) {
				return true;
			}
		}
		return false;
	}

	private static boolean containsNonRegisterVars(IRVarInfos infos, List<IRInstruction> instructions) {
		if (infos.cantBeRegister().size() > 0) {
			return true;
		}

		final class GlobalVarConsumer implements Consumer<IRVar> {
			private boolean accessesGlobalVar;

			@Override
			public void accept(IRVar var) {
				accessesGlobalVar |= var.scope() == VariableScope.global;
			}
		}
		final GlobalVarConsumer varConsumer = new GlobalVarConsumer();

		for (IRInstruction instruction : instructions) {
			IRUtils.getVars(instruction, varConsumer, varConsumer);
			if (varConsumer.accessesGlobalVar) {
				return true;
			}
		}
		return false;
	}

	private static IRVar deriveVar(IRVar var, int reg) {
		return reg < 0 ? var : var.asRegister(reg);
	}
}
