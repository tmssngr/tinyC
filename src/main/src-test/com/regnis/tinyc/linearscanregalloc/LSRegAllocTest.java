package com.regnis.tinyc.linearscanregalloc;

import com.regnis.tinyc.ast.*;
import com.regnis.tinyc.ir.*;

import java.util.*;

import org.junit.*;

import static org.junit.Assert.*;

/**
 * @author Thomas Singer
 */
public class LSRegAllocTest {

	private static final int U8_SIZE = 1;

	@Test
	public void testSimplest() {
		final int r0 = 0;
		final int r1 = 1;
		final IRVar varFour = new IRVar("four", 0, VariableScope.function, Type.U8);
		final IRVar varThree = new IRVar("three", 1, VariableScope.function, Type.U8);
		final IRVar varOne = new IRVar("one", 2, VariableScope.function, Type.U8);
		final IRVarInfos globalVarInfos = new IRVarInfos(List.of(), Set.of(), null);
		final IRFunction function = new IRFunction(
				"simple", Type.U8,
				new IRVarInfos(List.of(
						new IRVarDef(varFour, U8_SIZE),
						new IRVarDef(varThree, U8_SIZE),
						new IRVarDef(varOne, U8_SIZE)
				), Set.of(), globalVarInfos),
				List.of(
						new IRMove(varFour, 4),
						new IRMove(varThree, 3),
						new IRMove(varOne, varFour),
						new IRBinary(varOne, IRBinary.Op.Sub, varOne, varThree),
						new IRRetValue(varOne)
				)
		);
		final LSCallingConventionProvider callingConventionProvider = (targetType, argTypes) -> LSCallingConvention.createX86CallingConvention(2, 0);
		final IRFunction regAllocFunction = LSRegAlloc.process(function, null, true, 2, 3, callingConventionProvider, Type.I64);
		final Iterator<IRInstruction> it = regAllocFunction.instructions().iterator();
		assertEquals(new IRMove(varFour.asRegister(r0), 4), it.next());
		assertEquals(new IRMove(varThree.asRegister(r1), 3), it.next());
		assertEquals(new IRBinary(varOne.asRegister(r0), IRBinary.Op.Sub, varOne.asRegister(r0), varThree.asRegister(r1)), it.next());
		assertFalse(it.hasNext());
	}

	@Test
	public void testRegisterHint() {
		final int rRet = 0;
		final int rArg1 = 1;
		final int rArg2 = 2;
		final IRVar argA = new IRVar("a", 0, VariableScope.parameter, Type.U8);
		final IRVar argB = new IRVar("b", 1, VariableScope.parameter, Type.U8);
		final IRVar varT2 = new IRVar("t2", 2, VariableScope.function, Type.U8);
		final IRVarInfos globalVarInfos = new IRVarInfos(List.of(), Set.of(), null);
		final IRFunction function = new IRFunction(
				"simple", Type.U8,
				new IRVarInfos(List.of(
						new IRVarDef(argA, U8_SIZE),
						new IRVarDef(argB, U8_SIZE),
						new IRVarDef(varT2, U8_SIZE)
				), Set.of(), globalVarInfos),
				List.of(
						new IRMove(varT2, argA),
						new IRBinary(varT2, IRBinary.Op.Add, varT2, argB),
						new IRRetValue(varT2)
				)
		);
		final LSCallingConventionProvider callingConventionProvider = (targetType, argTypes) -> LSCallingConvention.createX86CallingConvention(2, 0);
		final IRFunction regAllocFunction = LSRegAlloc.process(function, null, true, 2, 3, callingConventionProvider, Type.I64);
		final Iterator<IRInstruction> it = regAllocFunction.instructions().iterator();
		assertEquals(new IRMove(varT2.asRegister(rRet), argA.asRegister(rArg1)), it.next());
		assertEquals(new IRBinary(varT2.asRegister(rRet), IRBinary.Op.Add, varT2.asRegister(rRet), argB.asRegister(rArg2)), it.next());
		assertFalse(it.hasNext());
	}

	@Test
	public void testSplitLiveInterval() {
		final int rRet = 0;
		final int rArg1 = 1;
		final int rSpill = 2;
		final IRVar varA = new IRVar("a", 0, VariableScope.function, Type.U8);
		final IRVar varB = new IRVar("b", 1, VariableScope.function, Type.U8);
		final IRVar varMVA = new IRVar(LSRegAlloc.MEM_VAR_ADDRESS, 2, VariableScope.function, Type.pointer(Type.VOID));
		final IRVarInfos globalVarInfos = new IRVarInfos(List.of(), Set.of(), null);
		final IRFunction function = new IRFunction(
				"simple", Type.U8,
				new IRVarInfos(List.of(
						new IRVarDef(varA, U8_SIZE),
						new IRVarDef(varB, U8_SIZE)
				), Set.of(), globalVarInfos),
				List.of(
						new IRMove(varA, 1),
						new IRCall(varB, Type.U8, "foo", IRValue.toValues(varA)),
						new IRBinary(varA, IRBinary.Op.Add, varA, varB),
						new IRRetValue(varA)
				)
		);
		final LSCallingConventionProvider callingConventionProvider = (targetType, argTypes) -> LSCallingConvention.createX86CallingConvention(1, 1);
		final IRFunction regAllocFunction = LSRegAlloc.process(function, null, true, 2, 3, callingConventionProvider, Type.I64);
		final Iterator<IRInstruction> it = regAllocFunction.instructions().iterator();
		assertEquals(new IRMove(varA.asRegister(rRet), 1), it.next());
		assertEquals(new IRMove(varA.asRegister(rArg1), varA.asRegister(rRet)), it.next());
		assertEquals(new IRAddrOf(varMVA.asRegister(rSpill), varA), it.next());
		assertEquals(new IRMemStore(varMVA.asRegister(rSpill), varA.asRegister(rRet)), it.next());
		assertEquals(new IRCall(varB.asRegister(rRet), Type.U8, "foo", IRValue.toValues(varA.asRegister(rArg1))), it.next());
		assertEquals(new IRAddrOf(varMVA.asRegister(rSpill), varA), it.next());
		assertEquals(new IRMemLoad(varA.asRegister(rArg1), varMVA.asRegister(rSpill)), it.next());
		assertEquals(new IRBinary(varA.asRegister(rArg1), IRBinary.Op.Add, varA.asRegister(rArg1), varB.asRegister(rRet)), it.next());
		assertEquals(new IRMove(varA.asRegister(rRet), varA.asRegister(rArg1)), it.next());
		assertFalse(it.hasNext());
	}

	@Test
	public void testZ8SpillPreservesValueOverwrittenByInversion() {
		final IRVar value = new IRVar("value", 0, VariableScope.function, Type.I16);
		final IRVar inverted = new IRVar("inverted", 0, VariableScope.register, Type.I16);
		final IRVar result = new IRVar("result", 1, VariableScope.function, Type.I32);
		final IRVarInfos globalVarInfos = new IRVarInfos(List.of(), Set.of(), null);
		final IRFunction function = new IRFunction("spillAcrossCall", Type.I32,
		                                           new IRVarInfos(List.of(
				                                           new IRVarDef(value, 2),
				                                           new IRVarDef(result, 4)
		                                           ), Set.of(), globalVarInfos),
		                                           List.of(
				                                           new IRMove(value, 7),
				                                           new IRUnary(IRUnary.Op.Not, inverted, value),
				                                           // these arguments occupy r0 through r14, so value cannot stay in a register pair across the call
				                                           new IRCall(null, Type.VOID, "clobber", List.of(
						                                           new IRValue(0, Type.I32),
						                                           new IRValue(0, Type.I16),
						                                           new IRValue(0, Type.U8),
						                                           new IRValue(0, Type.I64)
				                                           )),
				                                           new IRRetValue(value)
		                                           ));
		// Keep this test's forced-spill scenario independent of the target's register
		// count: with 32 registers the value survives the call in r15/r16 and no spill
		// is needed. Explicitly use 16 registers so the spill path is still exercised.
		final List<IRInstruction> instructions = LSRegAlloc.process(function, null, false, 14, 16,
		                                                           Z8CallingConventionProvider.INSTANCE, Type.I16).instructions();
		final IRUnary inversion = instructions.stream().filter(IRUnary.class::isInstance).map(IRUnary.class::cast).findFirst().orElseThrow();
		final IRMemStore spill = instructions.stream().filter(IRMemStore.class::isInstance).map(IRMemStore.class::cast).findFirst().orElseThrow();
		assertTrue("The spill must preserve the original value",
		           instructions.indexOf(spill) < instructions.indexOf(inversion) || spill.value().index() >= 2);
	}

	@Test
	public void testZ8MemStoreValueStaysInWorkingRegistersAfterSplit() {
		final IRVar value = new IRVar("value", 0, VariableScope.function, Type.I16);
		final IRVar inverted = new IRVar("inverted", 0, VariableScope.register, Type.I16);
		final IRVar result = new IRVar("result", 1, VariableScope.function, Type.I32);
		final IRVar addr = new IRVar("addr", 2, VariableScope.function, Type.pointer(Type.U8));
		final IRVarInfos globalVarInfos = new IRVarInfos(List.of(), Set.of(), null);
		final IRFunction function = new IRFunction("memStoreAcrossCall", Type.I32,
		                                           new IRVarInfos(List.of(
			                                           new IRVarDef(value, 2),
			                                           new IRVarDef(result, 4),
			                                           new IRVarDef(addr, 2)
		                                           ), Set.of(), globalVarInfos),
		                                           List.of(
			                                           new IRMove(value, 7),
			                                           new IRUnary(IRUnary.Op.Not, inverted, value),
			                                           new IRCall(null, Type.VOID, "clobber", List.of(
				                                           new IRValue(0, Type.I32),
				                                           new IRValue(0, Type.I16),
				                                           new IRValue(0, Type.U8),
				                                           new IRValue(0, Type.I64)
			                                           )),
			                                           new IRMove(addr, 0),
			                                           new IRMemStore(addr, value),
			                                           new IRRetValue(value)
		                                           ));
		final List<IRInstruction> instructions = LSRegAlloc.process(function, new LSArchitecture.Z8()).instructions();
		final IRMemStore store = instructions.stream()
				.filter(IRMemStore.class::isInstance)
				.map(IRMemStore.class::cast)
				.findFirst()
				.orElseThrow();
		final int valueReg = store.value().index();
		final int addrReg = store.addr().index();

		assertTrue("store value must start in a working register", valueReg >= 0 && valueReg < 16);
		assertTrue("store value must fit in working registers", valueReg + 1 < 16);
		assertTrue("store address must be an even working register", addrReg >= 0 && addrReg < 16 && addrReg % 2 == 0);
		assertTrue("store address must fit in working registers", addrReg + 1 < 16);
		assertNotEquals("store value and address must not share a register", valueReg, addrReg);

		final int storeIndex = instructions.indexOf(store);
		final IRMove copy = instructions.subList(0, storeIndex).stream()
				.filter(IRMove.class::isInstance)
				.map(IRMove.class::cast)
				.filter(move -> move.target().index() == valueReg)
				.reduce((first, second) -> second)
				.orElseThrow(() -> new AssertionError("no copy into the store value register"));
		final IRVar copySource = copy.source().var();
		assertNotNull("copy source must be a register", copySource);
		assertNotEquals("copy source and target must differ", copySource.index(), valueReg);
		assertNotEquals("copy must not overwrite the store address", valueReg, addrReg);
	}

	@Test
	public void testZ8SpillHelperUsesPointerCapableRegister() {
		final IRVar value = new IRVar("value", 0, VariableScope.function, Type.I16);
		final IRVar result = new IRVar("result", 1, VariableScope.function, Type.I32);
		final IRVarInfos globalVarInfos = new IRVarInfos(List.of(), Set.of(), null);
		final IRFunction function = new IRFunction("spillHelper", Type.I32,
			new IRVarInfos(List.of(new IRVarDef(value, 2), new IRVarDef(result, 4)),
			Set.of(), globalVarInfos),
			List.of(
				new IRMove(value, 7),
				// the clobber call occupies enough registers that `value`
				// must be spilled across it via the spill helper
				new IRCall(null, Type.VOID, "clobber", List.of(
					new IRValue(0, Type.I32),
					new IRValue(0, Type.I16),
					new IRValue(0, Type.U8),
					new IRValue(0, Type.I64)
				)),
				new IRRetValue(value)
			));
		final List<IRInstruction> instructions = LSRegAlloc.process(function, new LSArchitecture.Z8()).instructions();

		// The spill helper (MEM_VAR_ADDRESS) holds a 16-bit address that is used as
		// @rrX in lde / load / store, so it must be a pointer-capable register:
		// even-aligned and within the pointer-capable set. In this forced-spill
		// function the only memory-address operations are the spills, so every one of
		// them is the helper.
		//
		// Today the whole 16-register pool is pointer-capable and the helper is the top
		// even register (r14/r15). This pins that invariant so the planned change to
		// model pointer-capable vs. scalar-only registers keeps the helper pointer-
		// capable instead of drifting to "registerCount - 1", which would pick a
		// non-pointer register once scalar-only registers are added.
		final int pointerCapableRegisterCount = 16;
		for (IRInstruction instruction : instructions) {
			final IRVar mva = switch (instruction) {
				case IRAddrOf addrOf -> addrOf.target();
				case IRMemLoad load -> load.addr();
				case IRMemStore store -> store.addr();
				default -> null;
			};
			if (mva == null || mva.scope() != VariableScope.register) {
				continue;
			}
			final int reg = mva.index();
			assertTrue("spill helper register " + reg + " must be even (pointer-aligned)",
				reg % 2 == 0);
			assertTrue("spill helper register " + reg + " must be within the pointer-capable set",
				reg < pointerCapableRegisterCount);
		}
	}

	@Test
	public void testBlockEdgeSpillBeforeSplitReload() {
		final IRVar varRow = new IRVar("row", 0, VariableScope.function, Type.U8);
		final IRVar varLimit = new IRVar("limit", 1, VariableScope.function, Type.U8);
		final IRVar varCounter = new IRVar("counter", 2, VariableScope.function, Type.U8);
		final IRVar varMVA = new IRVar(LSRegAlloc.MEM_VAR_ADDRESS, 3, VariableScope.function, Type.pointer(Type.VOID)).asRegister(2);
		final IRVarInfos globalVarInfos = new IRVarInfos(List.of(), Set.of(), null);
		final IRFunction function = new IRFunction(
				"loop", Type.U8,
				new IRVarInfos(List.of(
						new IRVarDef(varRow, U8_SIZE),
						new IRVarDef(varLimit, U8_SIZE),
						new IRVarDef(varCounter, U8_SIZE)
				), Set.of(), globalVarInfos),
				List.of(
						new IRMove(varRow, 1),
						new IRMove(varLimit, 3),
						new IRMove(varCounter, 0),
						new IRCall(null, Type.VOID, "clobber", List.of()),
						new IRJump("check"),
						new IRLabel("body"),
						new IRBinary(varCounter, IRBinary.Op.Add, varCounter, varRow),
						new IRJump("check"),
						new IRLabel("check"),
						new IRBranch(IRCompare.Op.LtEq, varCounter, varLimit, "body", "end"),
						new IRLabel("end"),
						new IRRetValue(varCounter)
				)
		);
		final LSCallingConventionProvider callingConventionProvider = (targetType, argTypes) -> LSCallingConvention.createX86CallingConvention(1, 1);
		final List<IRInstruction> instructions = LSRegAlloc.process(function, null, true, 2, 3, callingConventionProvider, Type.I64).instructions();
		final Iterator<IRInstruction> it = instructions.iterator();
		assertEquals(new IRMove(varRow.asRegister(0), 1), it.next());
		assertEquals(new IRAddrOf(varMVA, varRow), it.next());
		assertEquals(new IRMemStore(varMVA, varRow.asRegister(0)), it.next());

		assertEquals(new IRMove(varLimit.asRegister(0), 3), it.next());
		assertEquals(new IRAddrOf(varMVA, varLimit), it.next());
		assertEquals(new IRMemStore(varMVA, varLimit.asRegister(0)), it.next());

		assertEquals(new IRMove(varCounter.asRegister(0), 0), it.next());
		assertEquals(new IRAddrOf(varMVA, varCounter), it.next());
		assertEquals(new IRMemStore(varMVA, varCounter.asRegister(0)), it.next());

		assertEquals(new IRCall(null, Type.VOID, "clobber", List.of()), it.next());

		assertEquals(new IRAddrOf(varMVA, varCounter), it.next());
		assertEquals(new IRMemLoad(varCounter.asRegister(0), varMVA), it.next());

		assertEquals(new IRAddrOf(varMVA, varRow), it.next());
		assertEquals(new IRMemLoad(varRow.asRegister(1), varMVA), it.next());

		assertEquals(new IRJump("check"), it.next());

		assertEquals(new IRLabel("body"), it.next());
		assertEquals(new IRAddrOf(varMVA, varCounter), it.next());
		assertEquals(new IRMemStore(varMVA, varCounter.asRegister(0)), it.next());

		assertEquals(new IRAddrOf(varMVA, varLimit), it.next());
		assertEquals(new IRMemStore(varMVA, varLimit.asRegister(1)), it.next());

		assertEquals(new IRAddrOf(varMVA, varRow), it.next());
		assertEquals(new IRMemLoad(varRow.asRegister(1), varMVA), it.next());

		assertEquals(new IRAddrOf(varMVA, varCounter), it.next());
		assertEquals(new IRMemLoad(varCounter.asRegister(0), varMVA), it.next());

		assertEquals(new IRBinary(varCounter.asRegister(0), IRBinary.Op.Add, varCounter.asRegister(0), varRow.asRegister(1)), it.next());
		assertEquals(new IRJump("check"), it.next());

		assertEquals(new IRLabel("check"), it.next());
		assertEquals(new IRAddrOf(varMVA, varRow), it.next());
		assertEquals(new IRMemStore(varMVA, varRow.asRegister(1)), it.next());

		assertEquals(new IRAddrOf(varMVA, varLimit), it.next());
		assertEquals(new IRMemLoad(varLimit.asRegister(1), varMVA), it.next());

		assertEquals(new IRBranch(IRCompare.Op.LtEq, varCounter.asRegister(0), varLimit.asRegister(1), "body", "end"), it.next());
		assertEquals(new IRJump("end"), it.next());

		assertEquals(new IRLabel("end"), it.next());
		assertFalse(it.hasNext());
	}

	@Test
	public void testIf() {
		final int rRet = 0;
		final int rArg1 = 1;
		final int rArg2 = 2;
		final IRVar varA = new IRVar("a", 0, VariableScope.parameter, Type.U8);
		final IRVar varB = new IRVar("b", 1, VariableScope.parameter, Type.U8);
		final IRVar varTmp = new IRVar("tmp", 2, VariableScope.function, Type.BOOL);
		final IRVarInfos globalVarInfos = new IRVarInfos(List.of(), Set.of(), null);
		final IRFunction function = new IRFunction(
				"if", Type.U8,
				new IRVarInfos(List.of(
						new IRVarDef(varA, U8_SIZE),
						new IRVarDef(varB, U8_SIZE),
						new IRVarDef(varTmp, U8_SIZE)
				), Set.of(), globalVarInfos),
				List.of(
						new IRCompare(varTmp, IRCompare.Op.Lt, varA, varB),
						new IRBranch(varTmp, false, "if_1_end", "if_1_then"),
						new IRLabel("if_1_then"),
						new IRRetValue(varB),
						new IRJump("ret"),
						new IRLabel("if_1_end"),
						new IRRetValue(varA),
						new IRLabel("ret")
				)
		);
		final LSCallingConventionProvider callingConventionProvider = (targetType, argTypes) -> LSCallingConvention.createX86CallingConvention(2, 0);
		final IRFunction regAllocFunction = LSRegAlloc.process(function, null, true, 2, 3, callingConventionProvider, Type.I64);
		final Iterator<IRInstruction> it = regAllocFunction.instructions().iterator();
		assertEquals(new IRCompare(varTmp.asRegister(rRet), IRCompare.Op.Lt, varA.asRegister(rArg1), varB.asRegister(rArg2)), it.next());
		assertEquals(new IRBranch(varTmp.asRegister(rRet), false, "if_1_end", "if_1_then"), it.next());
		assertEquals(new IRJump("if_1_then"), it.next());
		assertEquals(new IRLabel("if_1_end"), it.next());
		assertEquals(new IRMove(varA.asRegister(rRet), varA.asRegister(rArg1)), it.next());
		assertEquals(new IRJump("ret"), it.next());
		assertEquals(new IRLabel("if_1_then"), it.next());
		assertEquals(new IRMove(varB.asRegister(rRet), varB.asRegister(rArg2)), it.next());
		assertEquals(new IRJump("ret"), it.next());
		assertEquals(new IRLabel("ret"), it.next());
		assertFalse(it.hasNext());
	}

	@Test
	public void testPrintString() {
		final int rRet = 0;
		final int rArg1 = 1;
		final int rArg2 = 2;
		final int rNV1 = 3;
		final IRVar varStr = new IRVar("str", 0, VariableScope.parameter, Type.U8);
		final IRVar varLength = new IRVar("length", 1, VariableScope.function, Type.U8);
		final IRVarInfos globalVarInfos = new IRVarInfos(List.of(), Set.of(), null);
		final IRFunction function = new IRFunction(
				"printString", Type.U8,
				new IRVarInfos(List.of(
						new IRVarDef(varStr, 8),
						new IRVarDef(varLength, 2)
				), Set.of(), globalVarInfos),
				List.of(
						new IRCall(varLength, Type.U8, "strlen", IRValue.toValues(varStr)),
						new IRCall(null, Type.VOID, "printStringLength", IRValue.toValues(varStr, varLength))
				)
		);
		final LSCallingConventionProvider callingConventionProvider = (targetType, argTypes) -> LSCallingConvention.createX86CallingConvention(2, 0);
		final IRFunction regAllocFunction = LSRegAlloc.process(function, null, true, 4, 5, callingConventionProvider, Type.I64);
		final Iterator<IRInstruction> it = regAllocFunction.instructions().iterator();
		assertEquals(new IRMove(varStr.asRegister(rNV1), varStr.asRegister(rArg1)), it.next());
		// todo
		assertEquals(new IRMove(varStr.asRegister(rArg1), varStr.asRegister(rNV1)), it.next());
		assertEquals(new IRCall(varLength.asRegister(rRet), Type.U8, "strlen", IRValue.toValues(varStr.asRegister(rArg1))), it.next());
		assertEquals(new IRMove(varStr.asRegister(rArg1), varStr.asRegister(rNV1)), it.next());
		assertEquals(new IRMove(varLength.asRegister(rArg2), varLength.asRegister(rRet)), it.next());
		assertEquals(new IRCall(null, Type.VOID, "printStringLength", IRValue.toValues(varStr.asRegister(rArg1), varLength.asRegister(rArg2))), it.next());
		assertFalse(it.hasNext());
	}

	@Test
	public void testStackVar() {
		final IRVar varA = new IRVar("a", 0, VariableScope.function, Type.U8);
		final IRVar varB = new IRVar("b", 1, VariableScope.function, Type.U8);
		final IRVar varC = new IRVar("c", 2, VariableScope.function, Type.U8);
		final IRVar varT = new IRVar("t", 3, VariableScope.function, Type.U8);
		final IRVar varMVA = new IRVar(LSRegAlloc.MEM_VAR_ADDRESS, 4, VariableScope.function, Type.pointer(Type.VOID));
		final IRVarInfos globalVarInfos = new IRVarInfos(List.of(), Set.of(), null);
		final IRFunction function = new IRFunction(
				"simple", Type.U8,
				new IRVarInfos(List.of(
						new IRVarDef(varA, U8_SIZE),
						new IRVarDef(varB, U8_SIZE),
						new IRVarDef(varC, U8_SIZE),
						new IRVarDef(varT, U8_SIZE)
				), Set.of(), globalVarInfos),
				List.of(
						new IRMove(varA, 1),
						new IRMove(varB, 2),
						new IRMove(varC, 3),
						new IRCall(null, Type.VOID, "print", IRValue.toValues(varA)),
						new IRCall(null, Type.VOID, "print", IRValue.toValues(varB)),
						new IRMove(varT, varA),
						new IRBinary(varT, IRBinary.Op.Add, varT, varC),
						new IRCall(null, Type.VOID, "print", IRValue.toValues(varT)),
						new IRCall(null, Type.VOID, "print", IRValue.toValues(varC))
				)
		);
		final LSCallingConventionProvider callingConventionProvider = (targetType, argTypes) -> LSCallingConvention.createX86CallingConvention(2, 0);
		final IRFunction regAllocFunction = LSRegAlloc.process(function, null, true, 2, 3, callingConventionProvider, Type.I64);
		final IRVar varA0 = varA.asRegister(0);
		final IRVar varA1 = varA.asRegister(1);
		final IRVar varB1 = varB.asRegister(1);
		final IRVar varC0 = varC.asRegister(0);
		final IRVar varC1 = varC.asRegister(1);
		final IRVar varT1 = varT.asRegister(1);
		final IRVar varSpill2 = varMVA.asRegister(2);
		final Iterator<IRInstruction> it = regAllocFunction.instructions().iterator();
		assertEquals(new IRMove(varA0, 1), it.next());
		assertEquals(new IRMove(varB1, 2), it.next());

		assertEquals(new IRAddrOf(varSpill2, varB), it.next());
		assertEquals(new IRMemStore(varSpill2, varB1), it.next());

		assertEquals(new IRMove(varC1, 3), it.next());

		assertEquals(new IRAddrOf(varSpill2, varC), it.next());
		assertEquals(new IRMemStore(varSpill2, varC1), it.next());

		assertEquals(new IRMove(varA1, varA0), it.next());
		assertEquals(new IRAddrOf(varSpill2, varA), it.next());
		assertEquals(new IRMemStore(varSpill2, varA0), it.next());

		assertEquals(new IRCall(null, Type.VOID, "print", IRValue.toValues(varA1)), it.next());

		assertEquals(new IRAddrOf(varSpill2, varB), it.next());
		assertEquals(new IRMemLoad(varB1, varSpill2), it.next());

		assertEquals(new IRCall(null, Type.VOID, "print", IRValue.toValues(varB1)), it.next());

		assertEquals(new IRAddrOf(varSpill2, varA), it.next());
		assertEquals(new IRMemLoad(varA1, varSpill2), it.next());

		assertEquals(new IRAddrOf(varSpill2, varC), it.next());
		assertEquals(new IRMemLoad(varC0, varSpill2), it.next());

		assertEquals(new IRBinary(varT1, IRBinary.Op.Add, varT1, varC0), it.next());

		assertEquals(new IRAddrOf(varSpill2, varC), it.next());
		assertEquals(new IRMemStore(varSpill2, varC0), it.next());

		assertEquals(new IRCall(null, Type.VOID, "print", IRValue.toValues(varT1)), it.next());

		assertEquals(new IRAddrOf(varSpill2, varC), it.next());
		assertEquals(new IRMemLoad(varC1, varSpill2), it.next());

		assertEquals(new IRCall(null, Type.VOID, "print", IRValue.toValues(varC1)), it.next());
		assertFalse(it.hasNext());
	}
}
