package com.regnis.tinyc.linearscanregalloc;

import com.regnis.tinyc.ast.*;
import com.regnis.tinyc.ir.*;

import java.util.*;

import org.junit.*;

import static org.junit.Assert.*;

/**
 * @author Thomas Singer
 */
public class LSPreprocessorTest {

	@Test
	public void testArgs() {
		final IRVar a = new IRVar("a", 0, VariableScope.parameter, Type.I16);
		final IRVar b = new IRVar("b", 1, VariableScope.parameter, Type.I16);
		final IRVar c = new IRVar("c", 2, VariableScope.parameter, Type.I16);
		final IRVar d = new IRVar("d", 3, VariableScope.function, Type.I16);
		final IRVar arg02 = new IRVar("arg.0.2", 4, VariableScope.function, Type.I16);
		final IRVar arg03 = new IRVar("arg.0.3", 5, VariableScope.function, Type.I16);
		final LSCallingConventionProvider callingConventionProvider = (targetType, argTypes) -> LSCallingConvention.createX86CallingConvention(2, 0);
		final IRVarInfos globalVarInfos = new IRVarInfos(List.of(), Set.of(), null);
		final var result = LSPreprocessor.process(new IRFunction("name", Type.BOOL,
		                                                         new IRVarInfos(List.of(
				                                                         new IRVarDef(a, 2),
				                                                         new IRVarDef(b, 2),
				                                                         new IRVarDef(c, 2),
				                                                         new IRVarDef(d, 2)
		                                                         ), Set.of(), globalVarInfos),
		                                                         List.of(
				                                                         new IRBinary(d, IRBinary.Op.Add, a, b),
				                                                         new IRCall(c, Type.I16, "sub", IRValue.toValues(d, c, b, a)),
				                                                         new IRRetValue(c)
				                                                         //                           vvvv
		                                                         )), callingConventionProvider, null, true, Type.I64);
		assertEquals(new IRVarInfos(List.of(
				new IRVarDef(a, 2),
				new IRVarDef(b, 2),
				new IRVarDef(c, 2),
				new IRVarDef(d, 2),
				new IRVarDef(arg02, 2),
				new IRVarDef(arg03, 2)
		), Set.of(arg02, arg03), globalVarInfos), result.first());
		final Iterator<IRInstruction> it = result.second().iterator();
		assertEquals(new IRMove(a, a.asRegister(1)), it.next());
		assertEquals(new IRMove(b, b.asRegister(2)), it.next());
		assertEquals(new IRBinary(d, IRBinary.Op.Add, a, b), it.next());
		assertEquals(new IRMove(arg02, b), it.next());
		assertEquals(new IRMove(arg03, a), it.next());
		assertEquals(new IRMove(d.asRegister(1), d), it.next());
		assertEquals(new IRMove(c.asRegister(2), c), it.next());
		assertEquals(new IRCall(c.asRegister(0), Type.I16, "sub",
		                        IRValue.toValues(
				                        d.asRegister(1),
				                        c.asRegister(2),
				                        arg02,
				                        arg03
		                        )), it.next());
		assertEquals(new IRMove(c, c.asRegister(0)), it.next());
		assertEquals(new IRMove(c.asRegister(0), c), it.next());
		assertFalse(it.hasNext());
	}

	@Test
	public void testZ8WideReturnUsesRegister0() {
		final IRVar result = new IRVar("result", 0, VariableScope.function, Type.I64);
		final IRVarInfos globalVarInfos = new IRVarInfos(List.of(), Set.of(), null);
		final var processed = LSPreprocessor.process(new IRFunction("wideReturn", Type.I64,
		                                                         new IRVarInfos(List.of(
				                                                         new IRVarDef(result, 8)
		                                                         ), Set.of(), globalVarInfos),
		                                                         List.of(
				                                                         new IRCall(result, Type.I64, "makeWide", List.of()),
				                                                         new IRRetValue(result)
		                                                         )), Z8CallingConventionProvider.INSTANCE, null, false, Type.I16);
		assertEquals(8, Z8CallingConventionProvider.INSTANCE.getCallingConvention(Type.I64, List.of()).volatileRegisterCount());
		final Iterator<IRInstruction> it = processed.second().iterator();
		assertEquals(new IRCall(result.asRegister(0), Type.I64, "makeWide", List.of()), it.next());
		assertEquals(new IRMove(result, result.asRegister(0)), it.next());
		assertEquals(new IRMove(result.asRegister(0), result), it.next());
		assertFalse(it.hasNext());
	}

	@Test
	public void testPrintChar() {
		final IRVar varChr = new IRVar("chr", 0, VariableScope.parameter, Type.U8);
		final IRVar varT1 = new IRVar("t.1", 1, VariableScope.function, Type.POINTER_U8);
		final IRVar varT2 = new IRVar("t.2", 2, VariableScope.function, Type.I64);

		final IRVarInfos globalVarInfos = new IRVarInfos(List.of(), Set.of(varChr), null);
		final IRVarInfos localVarInfos = new IRVarInfos(List.of(
				new IRVarDef(varChr, 1),
				new IRVarDef(varT1, 8),
				new IRVarDef(varT2, 8)
		), Set.of(varChr), globalVarInfos);

		final LSCallingConventionProvider callingConventionProvider = (targetType, argTypes) -> LSCallingConvention.createX86CallingConvention(2, 0);
		final var result = LSPreprocessor.process(new IRFunction("printChar", Type.VOID, localVarInfos,
		                                                         List.of(
				                                                         new IRAddrOf(varT1, varChr),
				                                                         new IRMove(varT2, 1),
				                                                         new IRCall(null, Type.VOID, "printStringLength", IRValue.toValues(varT1, varT2)),
				                                                         new IRLabel("printChar_ret")
		                                                         )), callingConventionProvider, null, true, Type.I64);
		assertEquals(List.of(
				             new IRVarDef(varChr, 1),
				             new IRVarDef(varT1, 8),
				             new IRVarDef(varT2, 8)
		             ),
		             result.first().vars());
		final Iterator<IRInstruction> it = result.second().iterator();
		assertEquals(new IRMove(varChr, varChr.asRegister(1)), it.next());
		assertEquals(new IRAddrOf(varT1, varChr), it.next());
		assertEquals(new IRMove(varT2, 1), it.next());
		assertEquals(new IRMove(varT1.asRegister(1), varT1), it.next());
		assertEquals(new IRMove(varT2.asRegister(2), varT2), it.next());
		assertEquals(new IRCall(null, Type.VOID, "printStringLength", IRValue.toValues(varT1.asRegister(1), varT2.asRegister(2))), it.next());
		assertEquals(new IRLabel("printChar_ret"), it.next());
		assertFalse(it.hasNext());
	}
}