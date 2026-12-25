package com.regnis.tinyc.linearscanregalloc;

import com.regnis.tinyc.*;
import com.regnis.tinyc.ast.*;
import com.regnis.tinyc.ir.*;

import java.util.*;

import org.jetbrains.annotations.*;

/**
 * @author Thomas Singer
 */
final class LSAlgorithm {

	@NotNull
	public static Map<IRVar, LSInterval> perform(@NotNull Map<IRVar, LSInterval> varIntervals, @NotNull List<LSInterval> fixedIntervals, int registerCount, @Nullable Type pointerIntType, @NotNull LSAlgorithmLogger logger) {
		final LSAlgorithm algorithm = new LSAlgorithm(varIntervals, fixedIntervals, registerCount, pointerIntType, logger);
		return algorithm.run();
	}

	private final List<LSInterval> unhandled = new ArrayList<>();
	private final List<LSInterval> active = new ArrayList<>();
	private final List<LSInterval> inactive = new ArrayList<>();
	private final Map<IRVar, LSInterval> varToInterval = new LinkedHashMap<>();
	private final List<LSInterval> fixedIntervals = new ArrayList<>();
	private final Map<IRVar, LSInterval> varIntervals;
	private final LSAlgorithmLogger logger;
	private final int registerCount;
	private final int workingRegisterCount;
	@Nullable private final Type pointerIntType;

	private LSAlgorithm(@NotNull Map<IRVar, LSInterval> varIntervals, @NotNull List<LSInterval> fixedIntervals, int registerCount, @Nullable Type pointerIntType, @NotNull LSAlgorithmLogger logger) {
		Utils.assertTrue(registerCount > 1);
		this.varIntervals = varIntervals;
		this.registerCount = registerCount;
		this.workingRegisterCount = pointerIntType != null ? Math.min(16, registerCount) : registerCount;
		this.pointerIntType = pointerIntType;
		this.logger = logger;

		for (LSInterval interval : fixedIntervals) {
			final int register = interval.register();
			Utils.assertTrue(register >= 0);
			if (register < registerCount) {
				this.fixedIntervals.add(interval);
			}
		}
	}

	private Map<IRVar, LSInterval> run() {
		varIntervals.values().forEach(interval -> unhandled.add(new LSInterval(interval)));
		// if two intervals start at the same position,
		// the longer one should be before the shorter one
		unhandled.sort((o1, o2) -> {
			int result = o1.getFrom() - o2.getFrom();
			if (result == 0) {
				// flipped
				result = o2.getTo() - o1.getTo();
			}
			return result;
		});
		logger.initialize(unhandled);

		int prevFrom = 0;
		while (unhandled.size() > 0) {
			final LSInterval current = unhandled.removeFirst();
			final int from = current.getFrom();
			Utils.assertTrue(from >= prevFrom);
			prevFrom = from;
			makeActiveOrInactive(from, false, active, inactive);
			makeActiveOrInactive(from, true, inactive, active);
			logger.log("Unhandled:", unhandled);
			logger.log("Fixed:", fixedIntervals);
			logger.log("Active:", active);
			logger.log("Inactive:", inactive);
			logger.log("Current '" + current.toDebugString() + ":", current);

			final LSInterval registerPart = splitRegisterBoundary(current);
			if (registerPart != null) {
				addToUnhandled(registerPart);
			}
			if (!tryAllocateFree(current)) {
				allocateBlockedReg(current);
			}

			logger.log("");
		}

		active.forEach(this::addToDone);
		inactive.forEach(this::addToDone);
		return Collections.unmodifiableMap(varToInterval);
	}

	private void makeActiveOrInactive(int pos, boolean makeActive, List<LSInterval> from, List<LSInterval> to) {
		for (final Iterator<LSInterval> it = from.iterator(); it.hasNext(); ) {
			final LSInterval interval = it.next();
			final int lastTo = interval.getTo();
			if (pos >= lastTo) {
				it.remove();
				logger.log("->done:");
				logger.log(interval);
				addToDone(interval);
				continue;
			}

			if (makeActive == interval.contains(pos)) {
				logger.log(makeActive ? "-> active:" : "-> inactive:");
				logger.log(interval);
				it.remove();
				to.add(interval);
			}
		}
	}

	private boolean tryAllocateFree(LSInterval current) {
		final RegisterPositions registersFreeUntil = newRegisterPositions(current);
		prepareFreeUntil(current, registersFreeUntil);
		registersFreeUntil.log("free until:", logger);

		final int currentTo = current.getTo();

		final int registerAmount = getRegisterAmount(current);
		final RegisterAffinity affinity = affinityFor(current);

		final int registerHint = current.getRegisterHint();
		int reg = getIdealRegister(registerHint, currentTo, registerAmount, registersFreeUntil, affinity);
		if (reg < 0) {
			return false;
		}

		final int maxFreeUntil = registersFreeUntil.get(reg, registerAmount);
		if (maxFreeUntil >= currentTo) {
			setRegister(current, reg);
			return true;
		}

		final LSUse firstUse = current.getUsedNext(0);
		if (firstUse == null) {
			addToDone(current);
			return true;
		}

		final int firstUsePos = firstUse.pos();
		if (firstUsePos > maxFreeUntil) {
			final LSInterval splitStartingWithUse = truncateAndSplit(current, firstUsePos - 1);
			addToDone(current);
			addToUnhandled(splitStartingWithUse);
			return true;
		}

		final int splitEnd = getIdealSplitEnd(current, maxFreeUntil);
		reg = getIdealRegister(registerHint, splitEnd, registerAmount, registersFreeUntil, affinity);
		Utils.assertTrue(reg >= 0);
		setRegister(current, reg);
		final LSInterval split = truncateAndSplit(current, splitEnd);
		if (firstUsePos > splitEnd) {
			addToDone(split);
			return true;
		}

		splitRemainingInterval(split)
				.setRegisterHint(registerHint);
		return true;
	}

	private RegisterAffinity affinityFor(@NotNull LSInterval interval) {
		if (pointerIntType == null) {
			return RegisterAffinity.ANY;
		}
		if (interval.requiresEvenRegister()) {
			return RegisterAffinity.EVEN;
		}
		if (interval.var().type().isPointer()) {
			return RegisterAffinity.PREFER_EVEN;
		}
		return RegisterAffinity.ANY;
	}

	private int getIdealRegister(int registerHint, int endExclusive, int registerAmount, RegisterPositions registersFreeUntil, RegisterAffinity affinity) {
		if (registerHint >= 0) {
			if (affinity == RegisterAffinity.EVEN) {
				Utils.assertTrue((registerHint & 1) == 0);
			}
			if (registersFreeUntil.get(registerHint, registerAmount) >= endExclusive) {
				return registerHint;
			}
		}

		// For EVEN and PREFER_EVEN, first look for an even register that fits.
		if (affinity == RegisterAffinity.EVEN || affinity == RegisterAffinity.PREFER_EVEN) {
			final int evenReg = findFittingRegister(registersFreeUntil, endExclusive, registerAmount, true);
			if (evenReg >= 0) {
				return evenReg;
			}
		}

		if (affinity == RegisterAffinity.EVEN) {
			// EVEN-only: fall back to the even max (may not fit, triggering a split).
			return registersFreeUntil.getMax(registerAmount, true);
		}

		// ANY, or the PREFER_EVEN fallback: prefer the lowest any-parity register.
		final int anyReg = findFittingRegister(registersFreeUntil, endExclusive, registerAmount, false);
		if (anyReg >= 0) {
			return anyReg;
		}
		return registersFreeUntil.getMax(registerAmount, false);
	}

	/**
	 * Returns a register that fits until endExclusive (exact fit, then first fit),
	 * or -1 if none fits. Scans even starts only when onlyEvenRegisters is set.
	 */
	private int findFittingRegister(RegisterPositions registersFreeUntil, int endExclusive, int registerAmount, boolean onlyEvenRegisters) {
		final int exactReg = registersFreeUntil.getExact(endExclusive, registerAmount, onlyEvenRegisters);
		if (exactReg >= 0) {
			return exactReg;
		}
		return registersFreeUntil.getFirstFit(endExclusive, registerAmount, onlyEvenRegisters);
	}

	/**
	 * The least-used register (max free-until) for spilling.
	 * Prefers an even start for EVEN and PREFER_EVEN affinities.
	 */
	private int maxRegister(RegisterPositions positions, int registerAmount, RegisterAffinity affinity) {
		if (affinity == RegisterAffinity.EVEN || affinity == RegisterAffinity.PREFER_EVEN) {
			final int evenReg = positions.getMax(registerAmount, true);
			if (evenReg >= 0) {
				return evenReg;
			}
		}
		return positions.getMax(registerAmount, false);
	}

	private void prepareFreeUntil(LSInterval current, RegisterPositions registersFreeUntil) {
		final int from = current.getFrom();
		for (LSInterval interval : fixedIntervals) {
			final int freeUntil = interval.getFreeUntil(from);
			registersFreeUntil.setMinPos(freeUntil, interval.register(), 1);
		}

		for (LSInterval interval : active) {
			setMinPos(-1, interval, registersFreeUntil);
		}

		for (LSInterval interval : inactive) {
			final int firstIntersection = LSInterval.getFirstIntersection(interval, current);
			if (firstIntersection >= 0) {
				setMinPos(firstIntersection, interval, registersFreeUntil);
			}
		}
	}

	private int getIdealSplitEnd(LSInterval interval, int maxPos) {
		final LSUse use = interval.getUseBefore(maxPos);
		if (use == null) {
			return maxPos + 1;
		}

		final int usePos = use.pos();
		Utils.assertTrue(usePos < maxPos);
		return usePos + 1;
	}

	/**
	 * The interval that is not used for the longest time is spilled because
	 * this frees a register as long as possible.
	 */
	private void allocateBlockedReg(LSInterval current) {
		final RegisterPositions registersUsedNext = newRegisterPositions(current);
		final RegisterPositions registersBlockedNext = newRegisterPositions(current);

		final int registerAmount = getRegisterAmount(current);
		final RegisterAffinity affinity = affinityFor(current);
		final int from = current.getFrom();
		prepareUseAndBlockPos(current, registersUsedNext, registersBlockedNext);

		registersUsedNext.log("used next:", logger);

		final LSUse firstUse = current.getUsedNext(0);
		Utils.assertTrue(firstUse != null);

		final int currentNextUse = firstUse.pos();
		final int reg = Math.max(maxRegister(registersUsedNext, registerAmount, affinity), 0);
		final int regUsedNextAt = registersUsedNext.get(reg, registerAmount);
		if (regUsedNextAt < currentNextUse) {
			// all active and inactive intervals are used before current, so it is best to spill current
			final LSInterval split = truncateAndSplit(current, currentNextUse - 1);
			addToDone(current);
			addToUnhandled(split);
			return;
		}

		registersBlockedNext.log("blocked next:", logger);
		final int regBlockedNextAt = registersBlockedNext.get(reg, registerAmount);
		if (regBlockedNextAt < current.getTo()) {
			// If the selected register has a blocked pos somewhere in the middle of current
			// then the register is not available for the whole lifetime. So current must be
			// split before the blocked pos and the split part be sorted to the unhandled list.
			int splitPos = regBlockedNextAt - 1;
			final LSUse prevUse = current.getUseBefore(splitPos);
			if (prevUse != null) {
				// todo: determine ideal split position, somewhere between `last use before (regBlockedNextAt - 1) -1` and `regBlockedNextAt - 1`
				Utils.assertTrue(prevUse.pos() < splitPos);
				splitPos = prevUse.pos() + 1;
			}
			final LSInterval split = truncateAndSplit(current, splitPos);
			splitRemainingInterval(split);
		}

		// A Z8 value might occupy multiple consecutive registers.
		// Hence, we need to exclude all intervals that somehow overlap,
		// even those starting before reg.
		for (final Iterator<LSInterval> it = active.iterator(); it.hasNext(); ) {
			final LSInterval interval = it.next();
			if (registersOverlap(interval, reg, registerAmount)) {
				it.remove();
				splitOffSpilledPart(from, interval);
			}
		}

		// Inactive intervals keep their assigned registers across lifetime holes.
		// They conflict only if both the register groups and future live ranges
		// overlap. Remove each victim before splitting; its remaining uses are requeued.
		for (final Iterator<LSInterval> it = inactive.iterator(); it.hasNext(); ) {
			final LSInterval interval = it.next();
			if (!registersOverlap(interval, reg, registerAmount)) {
				continue;
			}

			final int intersectionAt = LSInterval.getFirstIntersection(current, interval);
			if (intersectionAt >= 0) {
				it.remove();
				splitOffSpilledPart(from, interval);
			}
		}
		// All victims are removed now, so current can safely join the active list.
		setRegister(current, reg);
	}

	private boolean registersOverlap(LSInterval interval, int register, int registerAmount) {
		return interval.register() < register + registerAmount
		       && register < interval.register() + getRegisterAmount(interval);
	}

	private LSInterval splitRemainingInterval(LSInterval interval) {
		final LSUse nextUse = interval.getUsedNext(0);
		if (nextUse != null && nextUse.pos() > interval.getFrom()) {
			final LSInterval split = truncateAndSplit(interval, nextUse.pos() - 1);
			addToDone(interval);
			addToUnhandled(split);
			return split;
		}

		addToUnhandled(interval);
		return interval;
	}

	private void splitOffSpilledPart(int from, LSInterval interval) {
		if (interval.getFrom() == from) {
			interval.setRegister(-1);
			addToUnhandled(interval);
			return;
		}

		final LSInterval split = truncateAndSplit(interval, from);
		addToDone(interval);

		final LSUse usedNext = split.getUsedNext(from);
		if (usedNext != null) {
			final int usePos = usedNext.pos();
			if (usePos == split.getFrom()) {
				addToUnhandled(split);
				return;
			}

			final LSInterval usedPart = truncateAndSplit(split, usePos - 1);
			addToUnhandled(usedPart);
		}
		Utils.assertTrue(split.register() < 0);
		Utils.assertTrue(split.uses().isEmpty());
		addToDone(split);
	}

	private void prepareUseAndBlockPos(LSInterval current, RegisterPositions registersUsedNext, RegisterPositions registersBlockedNext) {
		// registersUsedNext[reg] stores the position where an interval with a register reg
		// assigned is used next. It is calculated by interating all active and inactive
		// intervals and searching their next use position after current's from-position.
		final int from = current.getFrom();
		for (LSInterval interval : active) {
			final LSUse usedNext = interval.getUsedNext(from + 1);
			if (usedNext != null) {
				setMinPos(usedNext.pos(), interval, registersUsedNext);
			}
		}

		for (LSInterval interval : inactive) {
			final int firstIntersection = LSInterval.getFirstIntersection(interval, current);
			if (firstIntersection >= 0) {
				final LSUse usedNext = interval.getUsedNext(firstIntersection);
				if (usedNext != null) {
					setMinPos(usedNext.pos(), interval, registersUsedNext);
				}
			}
		}

		// registersBlockedNext[reg] stores a hard limit for each register where the register
		// cannot be freed by spilling. This position is set by the fixed intervals. Setting
		// a blocked pos implicitly sets used-next pos, so used-next pos of a register never
		// is higher than blocked pos.
		for (LSInterval interval : fixedIntervals) {
			final int blockedAt = interval.getFreeUntil(from);
			final int register = interval.register();
			registersUsedNext.setMinPos(blockedAt, register, 1);
			registersBlockedNext.setMinPos(blockedAt, register, 1);
		}
	}

	private void setMinPos(int pos, LSInterval interval, RegisterPositions registersFreeUntil) {
		final int registerAmount = getRegisterAmount(interval);
		registersFreeUntil.setMinPos(pos, interval.register(), registerAmount);
	}

	private int getRegisterAmount(LSInterval interval) {
		return pointerIntType != null
				? Type.getSize(interval.var().type(), pointerIntType)
				: 1;
	}

	@NotNull
	private LSInterval truncateAndSplit(LSInterval interval, int pos) {
		logger.log("Split", interval);
		final LSInterval split = interval.truncateAndSplit(pos);
		logger.log("into", interval);
		logger.log("and", split);
		return split;
	}

	/**
	 * Splits before the first use that needs a stronger register constraint than the first use.
	 * The head keeps the first use's constraint, so an unconstrained head may use absolute
	 * registers while memory operands stay in the working-register range. Uses after a stronger
	 * use may be weaker again; the split-off tail is checked again when it is handled, and its
	 * first use decides its constraint.
	 */
	@Nullable
	private LSInterval splitRegisterBoundary(@NotNull LSInterval current) {
		if (current.uses().isEmpty()) {
			return null;
		}

		final LSUse firstUse = current.uses().getFirst();
		final LSUse.RegisterConstraint firstConstraint = firstUse.constraint();
		for (int i = 1; i < current.uses().size(); i++) {
			final LSUse use = current.uses().get(i);
			if (use.constraint().isStrongerThan(firstConstraint)) {
				if (use.pos() >= current.getTo()) {
					return null;
				}
				final int splitPos = use.pos() - 1;
				if (splitPos <= current.getFrom()) {
					return truncateAndSplit(current, use.pos());
				}
				return truncateAndSplit(current, splitPos);
			}
		}
		return null;
	}

	private RegisterPositions newRegisterPositions(LSInterval current) {
		final int limit = current.requiresWorkingRegister() ? workingRegisterCount : registerCount;
		return new RegisterPositions(registerCount, limit);
	}

	private void addToUnhandled(LSInterval split) {
		split.setRegister(-1);

		int pos = Collections.binarySearch(unhandled, split, (i1, i2) -> {
			final int from1 = i1.getFrom();
			final int from2 = i2.getFrom();
			if (from1 != from2) {
				return from1 - from2;
			}
			final LSUse nextUse1 = i1.getUsedNext(0);
			final LSUse nextUse2 = i2.getUsedNext(0);
			final int nextUsePos1 = nextUse1 != null ? nextUse1.pos() : Integer.MAX_VALUE;
			final int nextUsePos2 = nextUse2 != null ? nextUse2.pos() : Integer.MAX_VALUE;
			return nextUsePos2 - nextUsePos1;
		});
		if (pos < 0) {
			pos = -1 - pos;
		}
		unhandled.add(pos, split);
	}

	private void setRegister(LSInterval current, int reg) {
		Utils.assertTrue(reg >= 0);

		if (affinityFor(current) == RegisterAffinity.EVEN) {
			Utils.assertTrue((reg & 1) == 0);
		}
		if (current.requiresWorkingRegister()) {
			Utils.assertTrue(reg + getRegisterAmount(current) <= workingRegisterCount);
		}

		logger.log(current.getName() + ": assigned r" + reg);
		current.setRegister(reg);
		active.add(current);
	}

	private void addToDone(@NotNull LSInterval interval) {
		logger.log("Done", interval);
		final IRVar var = interval.var();
		final LSInterval prevInterval = varToInterval.get(var);
		if (prevInterval == null
		    || prevInterval.getFrom() >= interval.getFrom()) {
			varToInterval.put(var, interval);
		}
	}

	/**
	 * How an interval should be placed relative to even registers:
	 * ANY allows any start, PREFER_EVEN tries an even start first then falls back to odd,
	 * EVEN allows an even start only.
	 */
	enum RegisterAffinity {
		ANY,
		PREFER_EVEN,
		EVEN
	}

	static final class RegisterPositions {
		private final int[] positions;
		private final int limit;

		public RegisterPositions(int registerCount) {
			this(registerCount, registerCount);
		}

		public RegisterPositions(int registerCount, int limit) {
			positions = new int[registerCount];
			this.limit = limit;
			Arrays.fill(positions, Integer.MAX_VALUE);
		}

		@Override
		public String toString() {
			return Arrays.toString(positions);
		}

		public void setMinPos(int pos, int register, int registerAmount) {
			for (; registerAmount > 0 && register < limit; registerAmount--, register++) {
				final int prev = positions[register];
				positions[register] = Math.min(pos, prev);
			}
		}

		public int get(int register, int registerAmount) {
			if (register < 0 || register >= limit || registerAmount > limit - register) {
				return -1;
			}

			int minPos = positions[register];
			while (--registerAmount > 0) {
				register++;
				if (register >= limit) {
					return -1;
				}
				minPos = Math.min(minPos, positions[register]);
			}
			return minPos;
		}

		public int getExact(int to, int registerAmount, boolean onlyEvenRegisters) {
			for (int reg = 0, amount = registerAmount; reg < limit; reg++) {
				final int pos = positions[reg];
				if (pos != to) {
					amount = registerAmount;
					continue;
				}

				amount--;
				if (amount > 0) {
					continue;
				}

				final int startReg = reg - registerAmount + 1;
				if (onlyEvenRegisters && (startReg & 1) > 0) {
					amount++;
					continue;
				}
				return startReg;
			}
			return -1;
		}

		public int getFirstFit(int to, int registerAmount, boolean onlyEvenRegisters) {
			final int highestReg = limit - registerAmount;
			for (int reg = 0; reg <= highestReg; reg += onlyEvenRegisters ? 2 : 1) {
				if (get(reg, registerAmount) >= to) {
					return reg;
				}
			}
			return -1;
		}

		public int getMax(int registerAmount, boolean onlyEvenRegisters) {
			final int highestReg = limit - registerAmount;
			int maxReg = -1;
			int max = 0;
			for (int reg = 0; reg <= highestReg; reg += onlyEvenRegisters ? 2 : 1) {
				final int pos = get(reg, registerAmount);
				if (pos > max) {
					max = pos;
					maxReg = reg;
				}
			}
			return maxReg;
		}

		public void log(String s, LSAlgorithmLogger logger) {
			logger.log(s);
			final StringBuilder buffer = new StringBuilder();
			for (int i = 0; i < positions.length; i++) {
				buffer.append(new Formatter().format("  r%02d", i));
			}
			logger.log(buffer.toString());
			buffer.setLength(0);
			for (final int position : positions) {
				buffer.append(new Formatter().format("  %3d", Math.min(999, position)));
			}
			logger.log(buffer.toString());
		}
	}
}
