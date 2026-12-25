package com.regnis.tinyc;

import com.regnis.tinyc.ast.*;
import com.regnis.tinyc.ir.*;
import com.regnis.tinyc.linearscanregalloc.*;

import java.io.*;
import java.nio.charset.*;
import java.util.*;

import org.jetbrains.annotations.*;

/**
 * @author Thomas Singer
 */
final class Z8AsmWriter extends AsmWriter {

	private final LSCallingConventionProvider callingConventionProvider;

	private int localJumpIndex;
	private Z8StackOffsets stackOffsets;

	public Z8AsmWriter(@NotNull BufferedWriter writer, @NotNull LSCallingConventionProvider callingConventionProvider, @NotNull TypeChecker.CanonicalNameProvider canonicalNameProvider) {
		super(writer, canonicalNameProvider);
		this.callingConventionProvider = callingConventionProvider;
	}

	@Override
	public void write(@NotNull IRProgram program) throws IOException {
		writeIndented(".const  RP    = %FD");
		writeIndented(".const  SPH   = %FE");
		writeIndented(".const  SPL   = %FF");
		writeNL();
		writeIndented(".org %e000");
		writeNL();
		writeIndented("srp  #%20");
		writeIndented("jr   " + canonicalNameProvider.canonicalFunctionName("main", List.of()));
		super.write(program);

		writePostamble(program.varInfos().vars(), program.stringLiterals());
	}

	@Override
	protected void writeFunction(IRFunction function) throws IOException {
		writeComment(function.toString());

		final List<IRInstruction> instructions = function.instructions();

		final IRVarInfos varInfos = function.varInfos();
		final List<IRVarDef> localVars = varInfos.vars();
		final LSCallingConvention callingConvention = callingConventionProvider.getCallingConvention(function.returnType(), varInfos.getArgumentTypes());
		final int firstNonVolatileRegister = callingConvention.volatileRegisterCount();
		final int globberedNonVolatileRegisterCount = getNonVolatileRegistersToPushPop(instructions, firstNonVolatileRegister);

		final List<List<IRVar>> callsArgs = getCallArgs(instructions);
		stackOffsets = Z8StackOffsets.createInstance(localVars, callsArgs, globberedNonVolatileRegisterCount, callingConventionProvider);

		final int localVarSpace = stackOffsets.localVarSpace();
		final int callArgSpace = stackOffsets.getCallArgSpace();
		writeVarOffsetAsComments(localVars);

		writeLabel(function.name());
		writeFunctionProlog(localVarSpace, firstNonVolatileRegister, globberedNonVolatileRegisterCount, callArgSpace);

		writeInstructions(instructions);

		writeFunctionEpilog(localVarSpace, firstNonVolatileRegister, globberedNonVolatileRegisterCount, callArgSpace);
		stackOffsets = null;
	}

	@Override
	protected void writeAddrOf(int addrReg, IRVar source) throws IOException {
		final VariableScope scope = source.scope();
		if (scope == VariableScope.global) {
			final String globalVarLabel = getGlobalVarName(source.index());
			writeIndented("ld   " + regName(addrReg) + ", #hi(" + globalVarLabel + ")");
			writeIndented("ld   " + regName(addrReg + 1) + ", #lo(" + globalVarLabel + ")");
			return;
		}

		Utils.assertTrue(scope == VariableScope.function
		                 || scope == VariableScope.parameter);

		int offset = stackOffsets.getOffset(source);
		Utils.assertTrue(offset >= 0, "impossible writing to register arg");

		writeIndented("ld   " + regName(addrReg) + ", SPH");
		writeIndented("ld   " + regName(addrReg + 1) + ", SPL");
		if (offset > 0) {
			writeIndented("add  " + regName(addrReg + 1) + ", #%" + byteToHex(offset));
			offset >>= 8;
			writeIndented("adc  " + regName(addrReg) + ", #%" + byteToHex(offset));
		}
	}

	@Override
	protected void writeBinaryRegReg(IRBinary.Op op, int targetReg, int leftReg, Type leftType, int rightReg, Type rightType) throws IOException {
		Utils.assertTrue(targetReg == leftReg);
		switch (op) {
		case Add -> {
			Utils.assertTrue(leftType.isInt() || leftType.isPointer());
			final int byteCount = getByteCount(leftType);
			Utils.assertTrue(byteCount == getByteCount(rightType));
			Utils.assertTrue(!isRegisterOverlap(targetReg, rightReg, byteCount));
			targetReg += byteCount - 1;
			rightReg += byteCount - 1;
			for (int i = 0; i < byteCount; i++, targetReg--, rightReg--) {
				writeIndented((i == 0 ? "add" : "adc")
				              + "  "
				              + regName(targetReg)
				              + ", "
				              + regName(rightReg));
			}
		}
		case Sub -> {
			Utils.assertTrue(leftType.isInt());
			final int byteCount = getByteCount(leftType);
			Utils.assertTrue(byteCount == getByteCount(rightType));
			Utils.assertTrue(!isRegisterOverlap(targetReg, rightReg, byteCount));
			targetReg += byteCount - 1;
			rightReg += byteCount - 1;
			for (int i = 0; i < byteCount; i++, targetReg--, rightReg--) {
				writeIndented((i == 0 ? "sub" : "sbc")
				              + "  "
				              + regName(targetReg)
				              + ", "
				              + regName(rightReg));
			}
		}
		case And -> {
			Utils.assertTrue(leftType.isInt());
			logic("and", targetReg, leftReg, rightReg, leftType, rightType);
		}
		case Or -> {
			Utils.assertTrue(leftType.isInt());
			logic("or ", targetReg, leftReg, rightReg, leftType, rightType);
		}
		case Xor -> {
			Utils.assertTrue(leftType.isInt());
			logic("xor", targetReg, leftReg, rightReg, leftType, rightType);
		}
		case ShiftLeft -> {
			Utils.assertTrue(leftType.isInt());
			final int localJumpIndex = ++this.localJumpIndex;
			final String nextLabel = ".next" + localJumpIndex;
			final String shiftLabel = ".shift" + localJumpIndex;
			rightReg += getByteCount(rightType) - 1;
			final String rightRegName = regName(rightReg);
			final int byteCount = getByteCount(leftType);
			writeIndented("or   " + rightRegName + ", " + rightRegName);
			writeIndented("jr   z, " + nextLabel);
			writeIndented("push " + rightRegName);
			writeLabel(shiftLabel);
			writeIndented("rcf");
			for (int i = targetReg + byteCount; i-- > targetReg; ) {
				writeIndented("rlc  " + regName(i));
			}
			writeIndented("djnz " + rightRegName + ", " + shiftLabel);
			writeIndented("pop  " + rightRegName);
			writeLabel(nextLabel);
		}
		case ShiftRight -> {
			Utils.assertTrue(leftType.isInt());
			final int localJumpIndex = ++this.localJumpIndex;
			final String nextLabel = ".next" + localJumpIndex;
			final String shiftLabel = ".shift" + localJumpIndex;
			rightReg += getByteCount(rightType) - 1;
			final String rightRegName = regName(rightReg);
			final int byteCount = getByteCount(leftType);
			writeIndented("or   " + rightRegName + ", " + rightRegName);
			writeIndented("jr   z, " + nextLabel);
			writeIndented("push " + rightRegName);
			writeLabel(shiftLabel);
			if (leftType.isUnsignedInt()) {
				writeIndented("rcf");
			}
			for (int i = 0; i < byteCount; i++) {
				if (leftType.isSignedInt() && i == 0) {
					writeIndented("sra  " + regName(targetReg + i));
				}
				else {
					writeIndented("rrc  " + regName(targetReg + i));
				}
			}
			writeIndented("djnz " + rightRegName + ", " + shiftLabel);
			writeIndented("pop  " + rightRegName);
			writeLabel(nextLabel);
		}
		case Mul -> {
			Utils.assertTrue(leftType.isInt());
			mulDivMod("call %00BA ; mul", leftReg, leftType, rightReg, rightType);
		}
		case Div -> {
			Utils.assertTrue(leftType.isInt());
			mulDivMod("call %00E0 ; div", leftReg, leftType, rightReg, rightType);
		}
		case Mod -> {
			Utils.assertTrue(leftType.isInt());
			mulDivMod("call %011F ; mod", leftReg, leftType, rightReg, rightType);
		}
		}
	}

	@Override
	protected void writeBinaryRegValue(IRBinary.Op op, int targetReg, int leftReg, Type leftType, int value) throws IOException {
		Utils.assertTrue(targetReg == leftReg);
		switch (op) {
		case Add -> {
			Utils.assertTrue(leftType.isInt() || leftType.isPointer());
			final int byteCount = getByteCount(leftType);
			if (byteCount == 1) {
				if (value == 1) {
					writeIndented("inc  " + regName(targetReg));
					return;
				}
				if (value == -1) {
					writeIndented("dec  " + regName(targetReg));
					return;
				}
			}
			else if (byteCount == 2 && (leftReg & 1) == 0) {
				if (value == 1) {
					writeIndented("incw " + regName(targetReg));
					return;
				}
				if (value == -1) {
					writeIndented("decw " + regName(targetReg));
					return;
				}
			}
			targetReg += byteCount - 1;
			for (int i = 0; i < byteCount; i++, targetReg--) {
				writeIndented((i == 0 ? "add" : "adc")
				              + "  "
				              + regName(targetReg)
				              + ", #%"
				              + byteToHex(value));
				value >>= 8;
			}
		}
		case Sub -> {
			Utils.assertTrue(leftType.isInt());
			final int byteCount = getByteCount(leftType);
			if (byteCount == 1) {
				if (value == 1) {
					writeIndented("dec  " + regName(targetReg));
					return;
				}
				if (value == -1) {
					writeIndented("inc  " + regName(targetReg));
					return;
				}
			}
			else if (byteCount == 2 && (leftReg & 1) == 0) {
				if (value == 1) {
					writeIndented("decw " + regName(targetReg));
					return;
				}
				if (value == -1) {
					writeIndented("incw " + regName(targetReg));
					return;
				}
			}
			targetReg += byteCount - 1;
			for (int i = 0; i < byteCount; i++, targetReg--) {
				writeIndented((i == 0 ? "sub" : "sbc")
				              + "  "
				              + regName(targetReg)
				              + ", #%"
				              + byteToHex(value));
				value >>= 8;
			}
		}
		case And -> {
			Utils.assertTrue(leftType.isInt());
			new LogicLiteral() {
				@Override
				protected String getCommand(String regName, int byteValue) {
					if (byteValue == 0xFF) {
						return null;
					}
					if (byteValue == 0) {
						return "clr  " + regName;
					}
					return "and  " + regName + ", #%" + byteToHex(byteValue);
				}
			}.write(targetReg, leftReg, leftType, value);
		}
		case Or -> {
			Utils.assertTrue(leftType.isInt());
			new LogicLiteral() {
				@Override
				protected String getCommand(String regName, int byteValue) {
					if (byteValue == 0) {
						return null;
					}
					if (byteValue == 0xFF) {
						return "ld  " + regName + ", #%" + byteToHex(byteValue);
					}
					return "or  " + regName + ", #%" + byteToHex(byteValue);
				}
			}.write(targetReg, leftReg, leftType, value);
		}
		case Xor -> {
			Utils.assertTrue(leftType.isInt());
			new LogicLiteral() {
				@Override
				protected String getCommand(String regName, int byteValue) {
					if (byteValue == 0) {
						return null;
					}
					if (byteValue == 0xFF) {
						return "com " + regName;
					}
					return "xor " + regName + ", #%" + byteToHex(byteValue);
				}
			}.write(targetReg, leftReg, leftType, value);
		}
		case ShiftLeft -> {
			Utils.assertTrue(leftType.isInt());
			final int byteCount = getByteCount(leftType);
			if (value == 8) {
				for (int i = 0; i < byteCount; i++, targetReg++) {
					if (i == byteCount - 1) {
						writeIndented("clr  " + regName(targetReg));
					}
					else {
						writeLd(targetReg, targetReg + 1);
					}
				}
				return;
			}
			if (value == 4 && byteCount == 1) {
				writeIndented("and  " + regName(targetReg) + ", #%0F");
				writeIndented("swap " + regName(targetReg));
				return;
			}

			for (; value > 0; value--) {
				boolean first = true;
				for (int reg = targetReg + byteCount; reg-- > targetReg; first = false) {
					if (first) {
						writeIndented("add " + regName(reg) + ", " + regName(reg));
					}
					else {
						writeIndented("adc " + regName(reg) + ", " + regName(reg));
					}
				}
			}
		}
		case ShiftRight -> {
			Utils.assertTrue(leftType.isInt());
			final int byteCount = getByteCount(leftType);
			if (value == 8) {
				for (int reg = targetReg + byteCount; reg-- > targetReg; ) {
					if (reg == targetReg) {
						if (leftType.isSignedInt()) {
							writeIndented("rl   " + regName(targetReg));
							writeIndented("sbc  " + regName(targetReg) + ", " + regName(targetReg));
						}
						else {
							writeIndented("clr  " + regName(targetReg));
						}
					}
					else {
						writeLd(reg, reg - 1);
					}
				}
				return;
			}
			if (value == 4 && byteCount == 1) {
				writeIndented("swap " + regName(targetReg));
				writeIndented("and  " + regName(targetReg) + ", #%0F");
				return;
			}

			for (; value > 0; value--) {
				if (leftType.isUnsignedInt()) {
					writeIndented("rcf");
				}
				for (int i = 0; i < byteCount; i++) {
					if (i == 0 && leftType.isSignedInt()) {
						writeIndented("sra  " + regName(targetReg + i));
					}
					else {
						writeIndented("rrc  " + regName(targetReg + i));
					}
				}
			}
		}
		case Mul -> {
			Utils.assertTrue(leftType.isInt());
			mulDivMod("call %00BA ; mul", leftReg, leftType, value);
		}
		case Div -> {
			Utils.assertTrue(leftType.isInt());
			mulDivMod("call %00E0 ; div", leftReg, leftType, value);
		}
		case Mod -> {
			Utils.assertTrue(leftType.isInt());
			mulDivMod("call %011F ; mod", leftReg, leftType, value);
		}
		}
	}

	@Override
	protected void writeBranchRegReg(IRCompare.Op op, int leftReg, int rightReg, Type leftRightType, String targetLabel) throws IOException {
		final int byteCount = getByteCount(leftRightType);

		if (byteCount == 1) {
			Utils.assertTrue(op == IRCompare.Op.Equals || op == IRCompare.Op.NotEquals || leftRightType.isInt());
			writeIndented("cp   " + regName(leftReg) + ", " + regName(rightReg));

			final boolean signed = leftRightType.isSignedInt();
			final String condition = compareOpToJumpCondition(op, signed);
			writeIndented("jr   " + condition + ", " + targetLabel);
			return;
		}

		switch (op) {
		case Lt -> {
			Utils.assertTrue(leftRightType.isInt());
			final boolean signed = leftRightType.isSignedInt();
			writeBranchRegReg(signed ? "lt" : "ult", "ult", "ult",
		                             leftReg, rightReg, byteCount, targetLabel);
		}
		case LtEq -> {
			Utils.assertTrue(leftRightType.isInt());
			final boolean signed = leftRightType.isSignedInt();
			writeBranchRegReg(signed ? "lt" : "ult", "ult", "ule",
		                               leftReg, rightReg, byteCount, targetLabel);
		}
		case GtEq -> {
			Utils.assertTrue(leftRightType.isInt());
			final boolean signed = leftRightType.isSignedInt();
			writeBranchRegReg(signed ? "gt" : "ugt", "ugt", "uge",
		                               leftReg, rightReg, byteCount, targetLabel);
		}
		case Gt -> {
			Utils.assertTrue(leftRightType.isInt());
			final boolean signed = leftRightType.isSignedInt();
			writeBranchRegReg(signed ? "gt" : "ugt", "ugt", "ugt",
		                             leftReg, rightReg, byteCount, targetLabel);
		}
		case Equals -> {
			final int localJumpIndex = ++this.localJumpIndex;
			final String nextLabel = ".notEquals" + localJumpIndex;
			// we compare from lower to higher byte because the lower one more often changes;
			// that way we potentially can avoid comparing the upper byte if it is equal
			leftReg += byteCount - 1;
			rightReg += byteCount - 1;
			for (int i = byteCount; i-- > 0; leftReg--, rightReg--) {
				writeIndented("cp   " + regName(leftReg) + ", " + regName(rightReg));
				final boolean isLast = i == 0;
				if (isLast) {
					writeIndented("jr   eq, " + targetLabel);
				}
				else {
					writeIndented("jr   ne, " + nextLabel);
				}
			}

			writeLabel(nextLabel);
		}
		case NotEquals -> {
			// we compare from lower to higher byte because the lower one more often changes;
			// that way we potentially can avoid comparing the upper byte if it is equal
			leftReg += byteCount - 1;
			rightReg += byteCount - 1;
			for (int i = byteCount; i-- > 0; leftReg--, rightReg--) {
				writeIndented("cp   " + regName(leftReg) + ", " + regName(rightReg));
				writeIndented("jr   ne, " + targetLabel);
			}
		}
		}
	}

	@Override
	protected void writeBranchRegValue(IRCompare.Op op, int leftReg, int rightValue, Type leftType, String targetLabel) throws IOException {
		final int byteCount = getByteCount(leftType);

		if (byteCount == 1) {
			Utils.assertTrue(op == IRCompare.Op.Equals || op == IRCompare.Op.NotEquals || leftType.isInt());
			writeIndented("cp   " + regName(leftReg) + ", #%" + byteToHex(rightValue));

			final boolean signed = leftType.isSignedInt();
			final String condition = compareOpToJumpCondition(op, signed);
			writeIndented("jr   " + condition + ", " + targetLabel);
			return;
		}

		final int[] bytes = toBytes(rightValue, byteCount);

		switch (op) {
		case Lt -> {
			Utils.assertTrue(leftType.isInt());
			final boolean signed = leftType.isSignedInt();
			writeBranchRegLit(signed ? "lt" : "ult", "ult", "ult",
		                             leftReg, byteCount, targetLabel, bytes);
		}
		case LtEq -> {
			Utils.assertTrue(leftType.isInt());
			final boolean signed = leftType.isSignedInt();
			writeBranchRegLit(signed ? "lt" : "ult", "ult", "ule",
		                               leftReg, byteCount, targetLabel, bytes);
		}
		case GtEq -> {
			Utils.assertTrue(leftType.isInt());
			final boolean signed = leftType.isSignedInt();
			writeBranchRegLit(signed ? "gt" : "ugt", "ugt", "uge",
		                               leftReg, byteCount, targetLabel, bytes);
		}
		case Gt -> {
			Utils.assertTrue(leftType.isInt());
			final boolean signed = leftType.isSignedInt();
			writeBranchRegLit(signed ? "gt" : "ugt", "ugt", "ugt",
		                             leftReg, byteCount, targetLabel, bytes);
		}
		case Equals -> {
			final int localJumpIndex = ++this.localJumpIndex;
			final String nextLabel = ".notEquals" + localJumpIndex;
			// we compare from lower to higher byte because the lower one more often changes;
			// that way we potentially can avoid comparing the upper byte if it is equal
			leftReg += byteCount - 1;
			for (int i = byteCount; i-- > 0; leftReg--) {
				writeIndented("cp   " + regName(leftReg) + ", #%" + byteToHex(bytes[i]));
				final boolean isLast = i == 0;
				if (isLast) {
					writeIndented("jr   eq, " + targetLabel);
				}
				else {
					writeIndented("jr   ne, " + nextLabel);
				}
			}

			writeLabel(nextLabel);
		}
		case NotEquals -> {
			// we compare from lower to higher byte because the lower one more often changes;
			// that way we potentially can avoid comparing the upper byte if it is equal
			leftReg += byteCount - 1;
			for (int i = byteCount; i-- > 0; leftReg--) {
				writeIndented("cp   " + regName(leftReg) + ", #%" + byteToHex(bytes[i]));
				writeIndented("jr   ne, " + targetLabel);
			}
		}
		}
	}

	@Override
	protected void writeCall(String name) throws IOException {
		writeIndented("call " + name);
	}

	@Override
	protected void writeCast(int targetReg, Type targetType, int sourceReg, Type sourceType) throws IOException {
		Utils.assertTrue(targetType.isInt());
		Utils.assertTrue(sourceType.isInt());
		final int targetByteCount = getByteCount(targetType);
		final int sourceByteCount = getByteCount(sourceType);
		final int equalByteCount = Math.min(targetByteCount, sourceByteCount);
		final int equalTargetReg = targetReg + targetByteCount - equalByteCount;
		final int equalSourceReg = sourceReg + sourceByteCount - equalByteCount;
		writeMove(equalTargetReg, equalSourceReg, equalByteCount);

		if (targetByteCount > sourceByteCount) {
			int zeroCount = targetByteCount - sourceByteCount;
			int reg = equalTargetReg - 1;
			if (sourceType.isSignedInt()) {
				writeLd(reg, equalTargetReg);
				writeIndented("rl   " + regName(reg));
				for (; zeroCount-- > 0; reg--) {
					writeIndented("sbc  " + regName(reg) + ", " + regName(reg));
				}
			}
			else {
				for (; zeroCount-- > 0; reg--) {
					writeIndented("ld   " + regName(reg) + ", #0");
				}
			}
		}
	}

	@Override
	protected void writeCompareRegReg(IRCompare.Op op, int targetReg, int leftReg, int rightReg, Type leftRightType) throws IOException {
		final int byteCount = getByteCount(leftRightType);
		Utils.assertTrue(!isRegisterOverlap(leftReg, rightReg, byteCount));

		if (byteCount == 1) {
			Utils.assertTrue(op == IRCompare.Op.Equals || op == IRCompare.Op.NotEquals || leftRightType.isInt());
			writeIndented("cp   " + regName(leftReg) + ", " + regName(rightReg));

			final int localJumpIndex = ++this.localJumpIndex;
			final String trueLabel = ".true" + localJumpIndex;
			final String nextLabel = "." + localJumpIndex;

			final boolean signed = leftRightType.isSignedInt();
			final String condition = compareOpToJumpCondition(op, signed);
			writeIndented("jr   " + condition + ", " + trueLabel);

			writeIndented("ld   " + regName(targetReg) + ", #0  ; false");
			writeIndented("jr   " + nextLabel);

			writeLabel(trueLabel);
			writeIndented("ld   " + regName(targetReg) + ", #1");

			writeLabel(nextLabel);
			return;
		}

		switch (op) {
		case Lt -> {
			Utils.assertTrue(leftRightType.isInt());
			final boolean signed = leftRightType.isSignedInt();
			writeCompareRegReg(signed ? "lt" : "ult", "ult", "ult",
		                              targetReg, leftReg, rightReg, byteCount);
		}
		case LtEq -> {
			Utils.assertTrue(leftRightType.isInt());
			final boolean signed = leftRightType.isSignedInt();
			writeCompareRegReg(signed ? "lt" : "ult", "ult", "ule",
		                                targetReg, leftReg, rightReg, byteCount);
		}
		case GtEq -> {
			Utils.assertTrue(leftRightType.isInt());
			final boolean signed = leftRightType.isSignedInt();
			writeCompareRegReg(signed ? "gt" : "ugt", "ugt", "uge",
		                                targetReg, leftReg, rightReg, byteCount);
		}
		case Gt -> {
			Utils.assertTrue(leftRightType.isInt());
			final boolean signed = leftRightType.isSignedInt();
			writeCompareRegReg(signed ? "gt" : "ugt", "ugt", "ugt",
		                              targetReg, leftReg, rightReg, byteCount);
		}
		case Equals -> {
			final int localJumpIndex = ++this.localJumpIndex;
			final String falseLabel = ".ne" + localJumpIndex;
			final String nextLabel = "." + localJumpIndex;
			for (int i = 0; i < byteCount; i++, leftReg++, rightReg++) {
				writeIndented("cp   " + regName(leftReg) + ", " + regName(rightReg));
				writeIndented("jr   ne, " + falseLabel);
			}

			writeIndented("ld   " + regName(targetReg) + ", #1  ; true");
			writeIndented("jr   " + nextLabel);

			writeLabel(falseLabel);
			writeIndented("ld   " + regName(targetReg) + ", #0");

			writeLabel(nextLabel);
		}
		case NotEquals -> {
			final int localJumpIndex = ++this.localJumpIndex;
			final String trueLabel = ".ne" + localJumpIndex;
			final String nextLabel = "." + localJumpIndex;
			for (int i = 0; i < byteCount; i++, leftReg++, rightReg++) {
				writeIndented("cp   " + regName(leftReg) + ", " + regName(rightReg));
				writeIndented("jr   ne, " + trueLabel);
			}

			writeIndented("ld   " + regName(targetReg) + ", #0  ; false");
			writeIndented("jr   " + nextLabel);

			writeLabel(trueLabel);
			writeIndented("ld   " + regName(targetReg) + ", #1");

			writeLabel(nextLabel);
		}
		}
	}

	@Override
	protected void writeCompareRegValue(IRCompare.Op op, int targetReg, int leftReg, Type leftRightType, int rightValue) throws IOException {
		final int byteCount = getByteCount(leftRightType);

		if (byteCount == 1) {
			Utils.assertTrue(op == IRCompare.Op.Equals || op == IRCompare.Op.NotEquals || leftRightType.isInt());
			writeIndented("cp   " + regName(leftReg) + ", #%" + byteToHex(rightValue));

			final boolean signed = leftRightType.isSignedInt();
			final String condition = compareOpToJumpCondition(op, signed);
			final int localJumpIndex = ++this.localJumpIndex;
			final String trueLabel = "." + condition + localJumpIndex;
			final String nextLabel = "." + localJumpIndex;
			writeIndented("jr   " + condition + ", " + trueLabel);
			writeIndented("ld   " + regName(targetReg) + ", #0  ; false");
			writeIndented("jr   " + nextLabel);
			writeLabel(trueLabel);
			writeIndented("ld   " + regName(targetReg) + ", #1");
			writeLabel(nextLabel);
			return;
		}

		final int[] bytes = toBytes(rightValue, byteCount);
		switch (op) {
		case Lt -> {
			Utils.assertTrue(leftRightType.isInt());
			final boolean signed = leftRightType.isSignedInt();
			writeCompareRegLit(signed ? "lt" : "ult", "ult", "ult",
		                              targetReg, leftReg, byteCount, bytes);
		}
		case LtEq -> {
			Utils.assertTrue(leftRightType.isInt());
			final boolean signed = leftRightType.isSignedInt();
			writeCompareRegLit(signed ? "lt" : "ult", "ult", "ule",
		                                targetReg, leftReg, byteCount, bytes);
		}
		case GtEq -> {
			Utils.assertTrue(leftRightType.isInt());
			final boolean signed = leftRightType.isSignedInt();
			writeCompareRegLit(signed ? "gt" : "ugt", "ugt", "uge",
		                                targetReg, leftReg, byteCount, bytes);
		}
		case Gt -> {
			Utils.assertTrue(leftRightType.isInt());
			final boolean signed = leftRightType.isSignedInt();
			writeCompareRegLit(signed ? "gt" : "ugt", "ugt", "ugt",
		                              targetReg, leftReg, byteCount, bytes);
		}
		case Equals -> {
			final int localJumpIndex = ++this.localJumpIndex;
			final String falseLabel = ".ne" + localJumpIndex;
			final String nextLabel = "." + localJumpIndex;
			for (int i = 0; i < byteCount; i++, leftReg++) {
				writeIndented("cp   " + regName(leftReg) + ", #%" + byteToHex(bytes[i]));
				writeIndented("jr   ne, " + falseLabel);
			}

			writeIndented("ld   " + regName(targetReg) + ", #1  ; true");
			writeIndented("jr   " + nextLabel);

			writeLabel(falseLabel);
			writeIndented("ld   " + regName(targetReg) + ", #0");

			writeLabel(nextLabel);
		}
		case NotEquals -> {
			final int localJumpIndex = ++this.localJumpIndex;
			final String trueLabel = ".ne" + localJumpIndex;
			final String nextLabel = "." + localJumpIndex;
			for (int i = 0; i < byteCount; i++, leftReg++) {
				writeIndented("cp   " + regName(leftReg) + ", #%" + byteToHex(bytes[i]));
				writeIndented("jr   ne, " + trueLabel);
			}

			writeIndented("ld   " + regName(targetReg) + ", #0  ; false");
			writeIndented("jr   " + nextLabel);

			writeLabel(trueLabel);
			writeIndented("ld   " + regName(targetReg) + ", #1");

			writeLabel(nextLabel);
		}
		}
	}

	@Override
	protected void writeJump(String label) throws IOException {
		writeIndented("jr   " + label);
		writeNL();
	}

	@Override
	protected void writeLiteral(int targetReg, Type type, int value) throws IOException {
		final int byteCount = getByteCount(type);
		final int[] bytes = toBytes(value, byteCount);
		for (int i = 0; i < byteCount; i++) {
			writeIndented("ld   " + regName(targetReg + i) + ", #%" + byteToHex(bytes[i]));
		}
	}

	@Override
	protected void writeMemLoad(int targetReg, Type type, int addrReg) throws IOException {
		final int byteCount = getByteCount(type);
		Utils.assertTrue((addrReg & 1) == 0);
		Utils.assertTrue(Utils.isInInterval(targetReg, 0, 15));
		Utils.assertTrue(Utils.isInInterval(targetReg + byteCount - 1, 0, 15));
		Utils.assertTrue(Utils.isInInterval(addrReg, 0, 15));
		for (int i = 0; i < byteCount; i++, targetReg++) {
			if (i > 0) {
				final StringBuilder buffer = new StringBuilder();
				buffer.append("incw ");
				buffer.append(regName(addrReg));
				writeIndented(buffer.toString());
			}
			final StringBuilder buffer = new StringBuilder();
			buffer.append("lde  ");
			buffer.append(regName(targetReg));
			buffer.append(", @r");
			buffer.append(regName(addrReg));
			writeIndented(buffer.toString());
		}
		// just to be sure (we don't know whether it is reused later)
		decAddrReg(addrReg, byteCount);
	}

	@Override
	protected void writeMemStore(int addrReg, int valueReg, Type type) throws IOException {
		final int byteCount = getByteCount(type);
		Utils.assertTrue((addrReg & 1) == 0);
		Utils.assertTrue(Utils.isInInterval(addrReg, 0, 15));
		Utils.assertTrue(Utils.isInInterval(valueReg, 0, 15));
		Utils.assertTrue(Utils.isInInterval(valueReg + byteCount - 1, 0, 15));
		for (int i = 0; i < byteCount; i++, valueReg++) {
			if (i > 0) {
				final StringBuilder buffer = new StringBuilder();
				buffer.append("incw ");
				buffer.append(regName(addrReg));
				writeIndented(buffer.toString());
			}
			final StringBuilder buffer = new StringBuilder();
			buffer.append("lde  @r");
			buffer.append(regName(addrReg));
			buffer.append(", ");
			buffer.append(regName(valueReg));
			writeIndented(buffer.toString());
		}
		// just to be sure (we don't know whether it is reused later)
		decAddrReg(addrReg, byteCount);
	}

	@Override
	protected void writeMove(int targetReg, int sourceReg, Type type) throws IOException {
		final int byteCount = getByteCount(type);
		writeMove(targetReg, sourceReg, byteCount);
	}

	@Override
	protected void writeString(int targetReg, Type targetType, int stringLiteralIndex) throws IOException {
		final String stringLabel = getStringLiteralName(stringLiteralIndex);
		writeIndented("ld   " + regName(targetReg) + ", #hi(" + stringLabel + ")");
		writeIndented("ld   " + regName(targetReg + 1) + ", #lo(" + stringLabel + ")");
	}

	@Override
	protected void writeUnary(IRUnary.Op op, int targetReg, Type targetType, int sourceReg, Type sourceType) throws IOException {
		Utils.assertTrue(Objects.equals(targetType, sourceType));
		final int byteCount = getByteCount(targetType);
		switch (op) {
		case Neg -> {
			if (sourceReg == targetReg) {
				for (int i = 0; i < byteCount; i++, targetReg++) {
					writeIndented("com  " + regName(targetReg));
				}

				if (byteCount == 1) {
					writeIndented("inc  " + regName(sourceReg));
				}
				else if (byteCount == 2 && (sourceReg & 1) == 0) {
					writeIndented("incw " + regName(sourceReg));
				}
				else {
					targetReg--;
					writeIndented("add  " + regName(targetReg) + ", #1");
					targetReg--;
					for (int i = 1; i < byteCount; i++, targetReg--) {
						writeIndented("adc  " + regName(targetReg) + ", #0");
					}
				}
				return;
			}
			Utils.assertTrue(!isRegisterOverlap(targetReg, sourceReg, byteCount));
			writeLiteral(targetReg, targetType, 0);
			writeBinaryRegReg(IRBinary.Op.Sub, targetReg, targetReg, targetType, sourceReg, sourceType);
		}
		case Not -> {
			if (sourceReg != targetReg) {
				writeMove(targetReg, sourceReg, targetType);
			}
			for (int i = 0; i < byteCount; i++, targetReg++) {
				writeIndented("com  " + regName(targetReg));
			}
		}
		case NotLog -> {
			Utils.assertTrue(targetType.equals(Type.BOOL));

			final int jumpIndex = ++this.localJumpIndex;
			final String nextLabel = "." + jumpIndex;

			final String sourceRegName = regName(sourceReg);
			final String targetRegName = regName(targetReg);

			writeIndented("or   " + sourceRegName + ", " + sourceRegName);
			writeIndented("ld   " + targetRegName + ", #0  ; false");
			writeIndented("jr   nz, " + nextLabel);
			writeIndented("ld   " + targetRegName + ", #1  ; true");
			writeLabel(nextLabel);
		}
		default -> throw new UnsupportedOperationException(String.valueOf(op));
		}
	}

	private void writeMove(int targetReg, int sourceReg, int byteCount) throws IOException {
		if (targetReg > sourceReg) {
			targetReg += byteCount - 1;
			sourceReg += byteCount - 1;
			for (int i = 0; i < byteCount; i++, targetReg--, sourceReg--) {
				writeLd(targetReg, sourceReg);
			}
		}
		else {
			for (int i = 0; i < byteCount; i++, targetReg++, sourceReg++) {
				writeLd(targetReg, sourceReg);
			}
		}
	}

	private void writeLd(int targetReg1, int sourceReg1) throws IOException {
		if (targetReg1 != sourceReg1) {
			writeIndented("ld   " + regName(targetReg1) + ", " + regName(sourceReg1));
		}
	}

	private void mulDivMod(String call, int leftReg, Type leftType, int rightReg, Type rightType) throws IOException {
		Utils.assertTrue(leftType == rightType);
		if (leftType == Type.U8) {
			writeIndented("clr  %12");
			writeIndented("ld   %13, " + regName(leftReg));
			writeIndented("clr  %14");
			writeIndented("ld   %15, " + regName(rightReg));
			writeIndented("srp  #%10");
			writeIndented(call);
			writeIndented("srp  #%20");
			writeIndented("ld   " + regName(leftReg) + ", %13");
		}
		else if (leftType == Type.I8) {
			// Sign-extend both 8-bit operands to 16 bits.
			writeIndented("ld   %12, " + regName(leftReg));
			writeIndented("rl   %12");
			writeIndented("sbc  %12, %12");
			writeIndented("ld   %13, " + regName(leftReg));
			writeIndented("ld   %14, " + regName(rightReg));
			writeIndented("rl   %14");
			writeIndented("sbc  %14, %14");
			writeIndented("ld   %15, " + regName(rightReg));
			writeIndented("srp  #%10");
			writeIndented(call);
			writeIndented("srp  #%20");
			writeIndented("ld   " + regName(leftReg) + ", %13");
		}
		else if (leftType == Type.I16) {
			writeIndented("ld   %12, " + regName(leftReg));
			writeIndented("ld   %13, " + regName(leftReg + 1));
			writeIndented("ld   %14, " + regName(rightReg));
			writeIndented("ld   %15, " + regName(rightReg + 1));
			writeIndented("srp  #%10");
			writeIndented(call);
			writeIndented("srp  #%20");
			writeIndented("ld   " + regName(leftReg) + ", %12");
			writeIndented("ld   " + regName(leftReg + 1) + ", %13");
		}
		else {
			notSupportedYet("mul/div/mod for " + leftType);
		}
	}

	private void mulDivMod(String call, int leftReg, Type leftType, int rightValue) throws IOException {
		if (leftType == Type.U8) {
			writeIndented("clr  %12");
			writeIndented("ld   %13, " + regName(leftReg));
			final int[] bytes = toBytes(rightValue, 2);
			writeIndented("ld   %14, #%" + byteToHex(bytes[0]));
			writeIndented("ld   %15, #%" + byteToHex(bytes[1]));
			writeIndented("srp  #%10");
			writeIndented(call);
			writeIndented("srp  #%20");
			writeIndented("ld   " + regName(leftReg) + ", %13");
		}
		else if (leftType == Type.I8) {
			// Sign-extend the left operand and the literal's low byte.
			writeIndented("ld   %12, " + regName(leftReg));
			writeIndented("rl   %12");
			writeIndented("sbc  %12, %12");
			writeIndented("ld   %13, " + regName(leftReg));
			final int[] bytes = toBytes((byte) rightValue, 2);
			writeIndented("ld   %14, #%" + byteToHex(bytes[0]));
			writeIndented("ld   %15, #%" + byteToHex(bytes[1]));
			writeIndented("srp  #%10");
			writeIndented(call);
			writeIndented("srp  #%20");
			writeIndented("ld   " + regName(leftReg) + ", %13");
		}
		else if (leftType == Type.I16) {
			writeIndented("ld   %12, " + regName(leftReg));
			writeIndented("ld   %13, " + regName(leftReg + 1));
			final int[] bytes = toBytes(rightValue, 2);
			writeIndented("ld   %14, #%" + byteToHex(bytes[0]));
			writeIndented("ld   %15, #%" + byteToHex(bytes[1]));
			writeIndented("srp  #%10");
			writeIndented(call);
			writeIndented("srp  #%20");
			writeIndented("ld   " + regName(leftReg) + ", %12");
			writeIndented("ld   " + regName(leftReg + 1) + ", %13");
		}
		else {
			notSupportedYet("mul/div/mod for " + leftType);
		}
	}

	private int getNonVolatileRegistersToPushPop(List<IRInstruction> instructions, int firstNonVolatileRegister) {
		final int maxReg = IRUtils.getMaxUsedReg(instructions, Type.I16);
		return Math.max(0, maxReg + 1 - firstNonVolatileRegister);
	}

	private void writePostamble(List<IRVarDef> globalVariables, List<IRStringLiteral> stringLiterals) throws IOException {
		if (globalVariables.size() > 0) {
			writeNL();
			writeGlobalVariables(globalVariables);
		}

		if (stringLiterals.size() > 0) {
			writeNL();
			writeStringLiterals(stringLiterals);
		}
	}

	private void writeGlobalVariables(List<IRVarDef> globalVariables) throws IOException {
		for (IRVarDef variable : globalVariables) {
			writeComment("variable " + variable.getString());
			writeLabel(getGlobalVarName(variable.var().index()));

			final StringBuilder buffer = new StringBuilder();
			int count = variable.size();
			while (count > 0) {
				buffer.append(".data");
				final int countPerRow = Math.min(32, count);
				buffer.repeat(" %00", countPerRow);
				writeIndented(buffer.toString());
				buffer.setLength(0);
				count -= countPerRow;
			}
		}
	}

	private void writeStringLiterals(List<IRStringLiteral> stringLiterals) throws IOException {
		for (IRStringLiteral literal : stringLiterals) {
			writeLabel(getStringLiteralName(literal.index()));

			final String encoded = encode(literal.text().getBytes(StandardCharsets.UTF_8));
			writeIndented(".data " + encoded);
		}
		writeNL();
	}

	private void logic(String op, int targetReg, int leftReg, int rightReg, Type leftType, Type rightType) throws IOException {
		Utils.assertTrue(targetReg == leftReg);
		final int byteCount = getByteCount(leftType);
		Utils.assertTrue(byteCount == getByteCount(rightType));
		Utils.assertTrue(!isRegisterOverlap(targetReg, rightReg, byteCount));
		for (int i = 0; i < byteCount; i++, targetReg++, rightReg++) {
			writeIndented(op + "  " + regName(targetReg) + ", " + regName(rightReg));
		}
	}

	private void writeBranchRegReg(String msbCondition, String middleCondition, String lsbCondition,
	                               int leftReg, int rightReg, int byteCount, String targetLabel) throws IOException {
		Utils.assertTrue(byteCount > 1);
		final int localJumpIndex = ++this.localJumpIndex;
		final String nextLabel = "." + msbCondition + localJumpIndex;

		for (int i = 0; i < byteCount; i++, leftReg++, rightReg++) {
			writeIndented("cp   " + regName(leftReg) + ", " + regName(rightReg));
			final boolean isMsb = i == 0;
			final boolean isLsb = i == byteCount - 1;
			if (isMsb) {
				writeIndented("jr   " + msbCondition + ", " + targetLabel);
				writeIndented("jr   ne, " + nextLabel);
			}
			else if (!isLsb) {
				writeIndented("jr   " + middleCondition + ", " + targetLabel);
				writeIndented("jr   ne, " + nextLabel);
			}
			else {
				writeIndented("jr   " + lsbCondition + ", " + targetLabel);
			}
		}

		writeLabel(nextLabel);
	}

	private void writeBranchRegLit(String msbCondition, String middleCondition, String lsbCondition,
	                               int leftReg, int byteCount, String targetLabel, int[] bytes) throws IOException {
		Utils.assertTrue(byteCount > 1);
		final int localJumpIndex = ++this.localJumpIndex;
		final String nextLabel = "." + msbCondition + localJumpIndex;

		for (int i = 0; i < byteCount; i++, leftReg++) {
			writeIndented("cp   " + regName(leftReg) + ", #%" + byteToHex(bytes[i]));
			final boolean isMsb = i == 0;
			final boolean isLsb = i == byteCount - 1;
			if (isMsb) {
				writeIndented("jr   " + msbCondition + ", " + targetLabel);
				writeIndented("jr   ne, " + nextLabel);
			}
			else if (!isLsb) {
				writeIndented("jr   " + middleCondition + ", " + targetLabel);
				writeIndented("jr   ne, " + nextLabel);
			}
			else {
				writeIndented("jr   " + lsbCondition + ", " + targetLabel);
			}
		}

		writeLabel(nextLabel);
	}

	private void writeCompareRegReg(String msbCondition, String middleCondition, String lsbCondition,
	                                int targetReg, int leftReg, int rightReg, int byteCount) throws IOException {
		final int localJumpIndex = ++this.localJumpIndex;
		final String trueLabel = ".true" + localJumpIndex;
		final String falseLabel = ".false" + localJumpIndex;
		final String nextLabel = "." + localJumpIndex;
		for (int i = 0; i < byteCount; i++, leftReg++, rightReg++) {
			writeIndented("cp   " + regName(leftReg) + ", " + regName(rightReg));
			final boolean isMsb = i == 0;
			final boolean isLsb = i == byteCount - 1;
			if (isMsb) {
				writeIndented("jr   " + msbCondition + ", " + trueLabel);
				writeIndented("jr   ne, " + falseLabel);
			}
			else if (!isLsb) {
				writeIndented("jr   " + middleCondition + ", " + trueLabel);
				writeIndented("jr   ne, " + falseLabel);
			}
			else {
				writeIndented("jr   " + lsbCondition + ", " + trueLabel);
			}
		}

		writeLabel(falseLabel);
		writeIndented("ld   " + regName(targetReg) + ", #0");
		writeIndented("jr   " + nextLabel);

		writeLabel(trueLabel);
		writeIndented("ld   " + regName(targetReg) + ", #1");

		writeLabel(nextLabel);
	}

	private void writeCompareRegLit(String msbCondition, String middleCondition, String lsbCondition,
	                                int targetReg, int leftReg, int byteCount, int[] bytes) throws IOException {
		final int localJumpIndex = ++this.localJumpIndex;
		final String trueLabel = ".true" + localJumpIndex;
		final String falseLabel = ".false" + localJumpIndex;
		final String nextLabel = "." + localJumpIndex;
		for (int i = 0; i < byteCount; i++, leftReg++) {
			writeIndented("cp   " + regName(leftReg) + ", #%" + byteToHex(bytes[i]));
			final boolean isMsb = i == 0;
			final boolean isLsb = i == byteCount - 1;
			if (isMsb) {
				writeIndented("jr   " + msbCondition + ", " + trueLabel);
				writeIndented("jr   ne, " + falseLabel);
			}
			else if (!isLsb) {
				writeIndented("jr   " + middleCondition + ", " + trueLabel);
				writeIndented("jr   ne, " + falseLabel);
			}
			else {
				writeIndented("jr   " + lsbCondition + ", " + trueLabel);
			}
		}

		writeLabel(falseLabel);
		writeIndented("ld   " + regName(targetReg) + ", #0");
		writeIndented("jr   " + nextLabel);

		writeLabel(trueLabel);
		writeIndented("ld   " + regName(targetReg) + ", #1");

		writeLabel(nextLabel);
	}

	private void writeVarOffsetAsComments(List<IRVarDef> localVars) throws IOException {
		final StringBuilder buffer = new StringBuilder();
		for (IRVarDef varDef : localVars) {
			final IRVar var = varDef.var();
			final int offset = stackOffsets.getOffset(var);
			buffer.setLength(0);
			if (var.scope() == VariableScope.parameter) {
				buffer.append("arg");
			}
			else {
				Utils.assertTrue(var.scope() == VariableScope.function);
				if (offset < 0) {
					continue;
				}
				buffer.append("var");
			}
			buffer.append(" ");
			buffer.append(var.name());
			buffer.append(" (");
			buffer.append(var.type());
			buffer.append("): ");
			if (offset < 0) {
				buffer.append("r");
				buffer.append(-1 - offset);
			}
			else {
				buffer.append("SP+");
				buffer.append(offset);
			}
			writeComment(buffer.toString());
		}
	}

	private void writeFunctionProlog(int localVarSpace, int firstNonVolatileRegister, int count, int callArgSpace) throws IOException {
		writeStackPointerDecrement(localVarSpace);
		if (count > 0) {
			writeComment("save clobbered non-volatile registers");
			for (int reg = firstNonVolatileRegister; count-- > 0; reg++) {
				writeIndented("push " + regName(reg));
			}
		}
		writeStackPointerDecrement(callArgSpace);
	}

	private void writeFunctionEpilog(int localVarSpace, int firstNonVolatileRegister, int count, int callArgSpace) throws IOException {
		writeStackPointerIncrement(callArgSpace);
		if (count > 0) {
			writeComment("restore clobbered non-volatile registers");
			for (int reg = firstNonVolatileRegister + count - 1; count-- > 0; reg--) {
				writeIndented("pop  " + regName(reg));
			}
		}
		writeStackPointerIncrement(localVarSpace);
		writeIndented("ret");
	}

	private void writeStackPointerDecrement(int amount) throws IOException {
		if (amount <= 0) {
			return;
		}
		if (amount > 6) {
			writeIndented("ld   %40, SPH");
			writeIndented("ld   %41, SPL");
			writeIndented("sub  %41, #%" + byteToHex(amount));
			amount >>= 8;
			writeIndented("sbc  %40, #%" + byteToHex(amount));
			// order matters! if an overflow in SPH happened, better let an
			// interrupt overwrite something further below in the stack than
			// in the active stack area
			writeIndented("ld   SPH, %40");
			writeIndented("ld   SPL, %41");
		}
		else {
			for (int i = 0; i < amount; i++) {
				writeIndented("decw SPH");
			}
		}
	}

	private void writeStackPointerIncrement(int amount) throws IOException {
		if (amount <= 0) {
			return;
		}
		if (amount > 6) {
			writeIndented("ld   %40, SPH");
			writeIndented("ld   %41, SPL");
			writeIndented("add  %41, #%" + byteToHex(amount));
			amount >>= 8;
			writeIndented("adc  %40, #%" + byteToHex(amount));
			// if SPH is unchanged, the order does not matter
			// but if it changed, it will be higher, so the worst that
			// can happen by an interrupt is overwriting stack memory
			// which is discarded anyway
			writeIndented("ld   SPL, %41");
			writeIndented("ld   SPH, %40");
		}
		else {
			for (int i = 0; i < amount; i++) {
				writeIndented("incw SPH");
			}
		}
	}

	private void decAddrReg(int addrReg, int byteCount) throws IOException {
		int amountToDec = byteCount - 1;
		if (amountToDec > 0) {
			if (amountToDec > 2) {
				writeIndented("sub  " + regName(addrReg + 1) + ", #" + amountToDec);
				writeIndented("sbc  " + regName(addrReg) + ", #0");
			}
			else {
				while (amountToDec-- > 0) {
					writeIndented("decw " + regName(addrReg));
				}
			}
		}
	}

	private String regName(int reg) {
		Utils.assertTrue(reg >= 0);
		Utils.assertTrue(reg < 32);
		if (reg < 16) {
			return "r" + reg;
		}
		return '%' + Utils.toHex(reg + 0x20, 2);
	}

	private int getByteCount(Type type) {
		return Type.getSize(type, Type.I16);
	}

	private boolean isRegisterOverlap(int reg1, int reg2, int byteCount) {
		if (reg2 < reg1) {
			final int tmp = reg1;
			reg1 = reg2;
			reg2 = tmp;
		}

		return reg1 + byteCount > reg2;
	}

	private void notSupportedYet(String text) throws IOException {
		writeIndented("Not supported yet: " + text);
	}

	@NotNull
	private static String compareOpToJumpCondition(IRCompare.Op op, boolean signed) {
		return switch (op) {
			case Lt -> signed ? "lt" : "ult";
			case LtEq -> signed ? "le" : "ule";
			case GtEq -> signed ? "ge" : "uge";
			case Gt -> signed ? "gt" : "ugt";
			case Equals -> "eq";
			case NotEquals -> "ne";
		};
	}

	private static String encode(byte[] bytes) {
		final StringBuilder buffer = new StringBuilder();
		boolean stringIsOpen = false;
		for (byte b : bytes) {
			if (b >= 0x20 && b < 0x7f && b != '\"') {
				if (!stringIsOpen) {
					if (buffer.length() > 0) {
						buffer.append(" ");
					}
					buffer.append('"');
					stringIsOpen = true;
				}
				buffer.append((char)b);
			}
			else {
				if (stringIsOpen) {
					buffer.append('"');
					stringIsOpen = false;
				}
				if (buffer.length() > 0) {
					buffer.append(" ");
				}
				buffer.append("%");
				Utils.toHex(b, 2, buffer);
			}
		}
		if (stringIsOpen) {
			buffer.append('"');
		}
		return buffer.toString();
	}

	@NotNull
	private static String byteToHex(int value) {
		return Utils.toHex(value & 0xFF, 2);
	}

	private static int[] toBytes(int value, int byteCount) {
		final int[] bytes = new int[byteCount];
		for (int i = byteCount; i-- > 0; value >>= 8) {
			bytes[i] = value & 0xFF;
		}
		return bytes;
	}

	private static String getGlobalVarName(int index) {
		return "var_" + index;
	}

	private static String getStringLiteralName(int index) {
		return "string_" + index;
	}

	private abstract class LogicLiteral {
		@Nullable
		protected abstract String getCommand(String regName, int byteValue);

		public void write(int targetReg, int leftReg, Type leftType, int rightValue) throws IOException {
			Utils.assertTrue(targetReg == leftReg);
			final int byteCount = getByteCount(leftType);
			for (int reg = targetReg + byteCount; reg-- > targetReg; ) {
				final int byteValue = rightValue & 0xFF;
				final String regName = regName(reg);
				final String command = getCommand(regName, byteValue);
				if (command != null) {
					writeIndented(command);
				}
				rightValue >>= 8;
			}
		}
	}
}
