package com.regnis.tinyc.linearscanregalloc;

import com.regnis.tinyc.ast.*;
import com.regnis.tinyc.ir.*;

import java.util.*;

import org.jetbrains.annotations.*;
import org.junit.*;

import static com.regnis.tinyc.linearscanregalloc.LSUse.*;
import static org.junit.Assert.*;

/**
 * @author Thomas Singer
 */
public class LSAlgorithmTest {

	private static final Type Z8_POINTER_INT_TYPE = Type.I16;

	@Test
	public void testRegisterPositions1() {
		final LSAlgorithm.RegisterPositions positions = createPos(List.of(2, 3, Integer.MAX_VALUE, Integer.MAX_VALUE, Integer.MAX_VALUE, Integer.MAX_VALUE));
		assertEquals(2, positions.get(0, 1));
		assertEquals(3, positions.get(1, 1));
		assertEquals(Integer.MAX_VALUE, positions.get(2, 1));
		assertEquals(0, positions.getExact(2, 1, false));
		assertEquals(1, positions.getExact(3, 1, false));
		assertEquals(2, positions.getMax(1, false));

		assertEquals(2, positions.get(0, 2));
		assertEquals(3, positions.get(1, 2));
		assertEquals(Integer.MAX_VALUE, positions.get(2, 2));
		assertEquals(-1, positions.getExact(2, 2, false));
		assertEquals(-1, positions.getExact(3, 2, false));
		assertEquals(2, positions.getMax(2, false));
	}

	@Test
	public void testRegisterPositions2() {
		final LSAlgorithm.RegisterPositions positions = createPos(List.of(2, 3, 3, 3, Integer.MAX_VALUE, Integer.MAX_VALUE));
		assertEquals(2, positions.get(0, 2));
		assertEquals(3, positions.get(1, 2));
		assertEquals(3, positions.get(2, 2));
		assertEquals(3, positions.get(3, 2));
		assertEquals(Integer.MAX_VALUE, positions.get(4, 2));
		assertEquals(1, positions.getExact(3, 2, false));
		assertEquals(2, positions.getExact(3, 2, true));
		assertEquals(4, positions.getMax(2, false));
		assertEquals(4, positions.getMax(2, true));
	}

	@Test
	public void testRegisterPositionsgetExtact() {
		assertEquals(0, createPos(List.of(6, 6, 3, 4, Integer.MAX_VALUE, Integer.MAX_VALUE)).getExact(6, 1, false));
		assertEquals(0, createPos(List.of(6, 6, 3, 4, Integer.MAX_VALUE, Integer.MAX_VALUE)).getExact(6, 1, true));
		assertEquals(2, createPos(List.of(6, 6, 3, 4, Integer.MAX_VALUE, Integer.MAX_VALUE)).getExact(3, 1, false));
		assertEquals(2, createPos(List.of(6, 6, 3, 4, Integer.MAX_VALUE, Integer.MAX_VALUE)).getExact(3, 1, true));
		assertEquals(3, createPos(List.of(6, 6, 3, 4, Integer.MAX_VALUE, Integer.MAX_VALUE)).getExact(4, 1, false));
		assertEquals(-1, createPos(List.of(6, 6, 3, 4, Integer.MAX_VALUE, Integer.MAX_VALUE)).getExact(4, 1, true));
		assertEquals(-1, createPos(List.of(6, 6, 3, 4, Integer.MAX_VALUE, Integer.MAX_VALUE)).getExact(5, 1, false));
		assertEquals(-1, createPos(List.of(6, 6, 3, 4, Integer.MAX_VALUE, Integer.MAX_VALUE)).getExact(5, 1, true));

		assertEquals(0, createPos(List.of(6, 6, 3, 4, Integer.MAX_VALUE, Integer.MAX_VALUE)).getExact(6, 2, false));
		assertEquals(0, createPos(List.of(6, 6, 3, 4, Integer.MAX_VALUE, Integer.MAX_VALUE)).getExact(6, 2, true));
		assertEquals(1, createPos(List.of(4, 6, 6, 4, Integer.MAX_VALUE, Integer.MAX_VALUE)).getExact(6, 2, false));
		assertEquals(-1, createPos(List.of(4, 6, 6, 4, Integer.MAX_VALUE, Integer.MAX_VALUE)).getExact(6, 2, true));
		assertEquals(2, createPos(List.of(4, 4, 6, 6)).getExact(6, 2, false));
		assertEquals(2, createPos(List.of(4, 4, 6, 6)).getExact(6, 2, true));
		assertEquals(-1, createPos(List.of(4, 4, 4, 6)).getExact(6, 2, false));
		assertEquals(-1, createPos(List.of(4, 4, 4, 6)).getExact(6, 2, true));
	}

	@Test
	public void testRegisterPositionsGetFirstFit() {
		final LSAlgorithm.RegisterPositions singleRegisterPositions = createPos(List.of(3, 6, 4, 8));
		assertEquals(0, singleRegisterPositions.getFirstFit(3, 1, false));
		assertEquals(0, singleRegisterPositions.getFirstFit(3, 1, true));
		assertEquals(1, singleRegisterPositions.getFirstFit(4, 1, false));
		assertEquals(2, singleRegisterPositions.getFirstFit(4, 1, true));
		assertEquals(3, singleRegisterPositions.getFirstFit(8, 1, false));
		assertEquals(-1, singleRegisterPositions.getFirstFit(8, 1, true));
		assertEquals(-1, singleRegisterPositions.getFirstFit(9, 1, false));
		assertEquals(-1, singleRegisterPositions.getFirstFit(9, 1, true));

		final LSAlgorithm.RegisterPositions registerPairPositions = createPos(List.of(3, 6, 7, 5, 8, Integer.MAX_VALUE));
		assertEquals(0, registerPairPositions.getFirstFit(3, 2, false));
		assertEquals(0, registerPairPositions.getFirstFit(3, 2, true));
		assertEquals(1, registerPairPositions.getFirstFit(6, 2, false));
		assertEquals(4, registerPairPositions.getFirstFit(6, 2, true));
		assertEquals(4, registerPairPositions.getFirstFit(8, 2, false));
		assertEquals(4, registerPairPositions.getFirstFit(8, 2, true));
		assertEquals(-1, registerPairPositions.getFirstFit(9, 2, false));
		assertEquals(-1, registerPairPositions.getFirstFit(9, 2, true));
	}

	@Test
	public void testCorrectPointerRegister() {
		// 0: a = 10
		// 2: b = &c
		// 4: &b = a
		final IRVar varA = new IRVar("a", 0, VariableScope.function, Type.U8);
		final IRVar varB = new IRVar("b", 0, VariableScope.function, Type.POINTER_U8);
		final LSInterval iA = LSInterval.testVar(varA, List.of(new LSRange(0, 4)), List.of(write(0), read(4)));
		final LSInterval iB = LSInterval.testVar(varB, List.of(new LSRange(2, 4)), List.of(write(2), read(4, LSUse.RegisterConstraint.EVEN_WORKING)));
		final Map<IRVar, LSInterval> varMap = toVarMap(iA, iB);
		final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(varMap, List.of(), 4, Z8_POINTER_INT_TYPE, new LSAlgorithmLoggerImpl(List.of()));

		assertEquals(2, intervals.size());

		LSInterval split = assertInterval(0, 4, 0, intervals.get(varA));
		assertNull(split);

		split = assertInterval(2, 4, 2, intervals.get(varB));
		assertNull(split);
	}

	@Test
	public void test1() {
		// 0: a = 1
		// 2: mov r0, a
		final IRVar varA = new IRVar("a", 0, VariableScope.function, Type.I16);
		final LSInterval interval = LSInterval.testVar(varA, List.of(new LSRange(0, 2)), List.of(write(0), read(2)));
		final Map<IRVar, LSInterval> varMap = toVarMap(interval);
		final List<LSInterval> fixedIntervals = List.of();
		{
			final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(varMap, fixedIntervals, 4, null, LSAlgorithmLogger.DUMMY);

			assertEquals(1, intervals.size());

			final LSInterval split = assertInterval(0, 2, 0, intervals.get(varA));
			assertNull(split);
		}
		{
			final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(varMap, fixedIntervals, 4, Z8_POINTER_INT_TYPE, LSAlgorithmLogger.DUMMY);

			assertEquals(1, intervals.size());

			final LSInterval split = assertInterval(0, 2, 0, intervals.get(varA));
			assertNull(split);
		}
	}

	@Test
	public void test2() {
		// 0: a = 1
		// 2: b = 2
		// 4: add a, b
		final IRVar varA = new IRVar("a", 0, VariableScope.function, Type.I16);
		final IRVar varB = new IRVar("b", 1, VariableScope.function, Type.I16);
		final LSInterval intervalA = LSInterval.testVar(varA, List.of(new LSRange(0, 4)), List.of(write(0), write(4)));
		final LSInterval intervalB = LSInterval.testVar(varB, List.of(new LSRange(2, 4)), List.of(write(2), read(4)));
		final Map<IRVar, LSInterval> varMap = toVarMap(intervalA, intervalB);
		final List<LSInterval> fixedIntervals = List.of();
		{
			final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(varMap, fixedIntervals, 4, null, LSAlgorithmLogger.DUMMY);

			assertEquals(2, intervals.size());

			LSInterval split = assertInterval(0, 4, 0, intervals.get(varA));
			assertNull(split);

			split = assertInterval(2, 4, 1, intervals.get(varB));
			//                           ^
			assertNull(split);
		}
		{
			final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(varMap, fixedIntervals, 4, Z8_POINTER_INT_TYPE, LSAlgorithmLogger.DUMMY);

			assertEquals(2, intervals.size());

			LSInterval split = assertInterval(0, 4, 0, intervals.get(varA));
			assertNull(split);

			split = assertInterval(2, 4, 2, intervals.get(varB));
			//                           ^
			assertNull(split);
		}
	}

	@Test
	public void test3() {
		//  0: move str, r1
		//  2: move r1, str
		//  4: call r0, strlen, [r1]
		//  6: move length, r0
		//  8: move r1, str
		// 10: move r2, length
		// 12: call _, printStringLength [r1, r2]
		// 14: @printString_ret:
		final IRVar varStr = new IRVar("str", 0, VariableScope.function, Type.I16);
		final IRVar varLength = new IRVar("length", 0, VariableScope.function, Type.I16);
		final LSInterval iStr = LSInterval.testVar(varStr, List.of(new LSRange(0, 8)),
		                                           List.of(write(0), read(2), read(8)));
		final LSInterval iLength = LSInterval.testVar(varLength, List.of(new LSRange(6, 10)),
		                                              List.of(write(6), read(10)));
		final Map<IRVar, LSInterval> varMap = toVarMap(iStr, iLength);
		{
			final List<LSInterval> fixedIntervals = List.of(
					LSInterval.testFixed(0, List.of(new LSRange(4, 6), new LSRange(12, 13))),
					LSInterval.testFixed(1, List.of(new LSRange(-1, 0), new LSRange(2, 5), new LSRange(8, 13))),
					LSInterval.testFixed(2, List.of(new LSRange(4, 5), new LSRange(10, 13)))
			);
			final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(varMap, fixedIntervals, 4, null, new LSAlgorithmLoggerImpl(List.of()));
			assertEquals(2, intervals.size());

			LSInterval split = assertInterval(0, 8, 3, intervals.get(varStr));
			assertNull(split);

			split = assertInterval(6, 10, 2, intervals.get(varLength));
			assertNull(split);
		}
		{
			final List<LSInterval> fixedIntervals = List.of(
					LSInterval.testFixed(0, List.of(new LSRange(4, 6), new LSRange(12, 13))),
					LSInterval.testFixed(1, List.of(new LSRange(4, 6), new LSRange(12, 13))),
					LSInterval.testFixed(2, List.of(new LSRange(-1, 0), new LSRange(2, 5), new LSRange(8, 13))),
					LSInterval.testFixed(3, List.of(new LSRange(-1, 0), new LSRange(2, 5), new LSRange(8, 13))),
					LSInterval.testFixed(4, List.of(new LSRange(4, 5), new LSRange(10, 13))),
					LSInterval.testFixed(5, List.of(new LSRange(4, 5), new LSRange(10, 13)))
			);
			final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(varMap, fixedIntervals, 8, Z8_POINTER_INT_TYPE, new LSAlgorithmLoggerImpl(List.of()));
			assertEquals(2, intervals.size());

			LSInterval split = assertInterval(0, 8, 6, intervals.get(varStr));
			assertNull(split);

			split = assertInterval(6, 10, 4, intervals.get(varLength));
			assertNull(split);
		}
	}

	@Test
	public void test4() {
		// 0: move a, 1
		// 2: call foo
		// 4: move r1, a
		// 6: call bar
		final IRVar varA = new IRVar("a", 0, VariableScope.function, Type.I16);
		final LSInterval interval = LSInterval.testVar(varA, List.of(new LSRange(0, 4)),
		                                               List.of(write(0), read(4)));
		final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(toVarMap(interval),
		                                                             List.of(
				                                                             LSInterval.testFixed(0, List.of(new LSRange(2), new LSRange(6))),
				                                                             LSInterval.testFixed(1, List.of(new LSRange(2), new LSRange(4, 7)))
		                                                             ), 2, null, new LSAlgorithmLoggerImpl(List.of()));
		assertEquals(1, intervals.size());

		LSInterval split = assertInterval(0, 1, 0, intervals.get(varA));
		assertNotNull(split);
		split = assertInterval(1, 3, -1, split);
		assertNotNull(split);
		split = assertInterval(3, 4, 1, split);
		assertNull(split);
	}

	@Test
	public void test5() {
		// 0: const a, 1
		// 2: move r1, a
		// 4: call r0, foo(r1)
		// 6: move b, r0
		// 8: add a, b
		// 10: move r0, a
		final IRVar varA = new IRVar("a", 0, VariableScope.function, Type.I16);
		final IRVar varB = new IRVar("b", 1, VariableScope.function, Type.I16);
		final LSInterval iA = LSInterval.testVar(varA, List.of(new LSRange(0, 10)),
		                                         List.of(write(0), read(2), write(8), read(10)));
		final LSInterval iB = LSInterval.testVar(varB, List.of(new LSRange(6, 8)),
		                                         List.of(write(6), read(8)));
		final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(toVarMap(iA, iB),
		                                                             List.of(
				                                                             LSInterval.testFixed(0, List.of(new LSRange(4, 6), new LSRange(10))),
				                                                             LSInterval.testFixed(1, List.of(new LSRange(2, 5)))
		                                                             ), 2, null, new LSAlgorithmLoggerImpl(List.of()));
		assertEquals(2, intervals.size());

		// iA
		LSInterval split = assertInterval(0, 3, 0, intervals.get(varA));
		assertNotNull(split);
		split = assertInterval(3, 7, -1, split);
		assertNotNull(split);
		split = assertInterval(7, 10, 1, split);
		assertNull(split);

		// iB
		split = assertInterval(6, 8, 0, intervals.get(varB));
		assertNull(split);
	}

	@Test
	public void testWideValueSpillsAllOverlappingRegistersZ8() {
		final List<LSInterval> inputs = new ArrayList<>();
		for (int index = 0; index < 4; index++) {
			final IRVar var = new IRVar("byte" + index, index, VariableScope.function, Type.U8);
			inputs.add(LSInterval.testVar(var, List.of(new LSRange(2 * index, 30 - 2 * index)),
			                              List.of(write(2 * index), read(30 - 2 * index))));
		}
		final IRVar wide = new IRVar("wide", 4, VariableScope.function, Type.I32);
		inputs.add(LSInterval.testVar(wide, List.of(new LSRange(8, 10)), List.of(write(8), read(10))));
		final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(toVarMap(inputs.toArray(LSInterval[]::new)),
		                                                             List.of(), 4, Z8_POINTER_INT_TYPE, LSAlgorithmLogger.DUMMY);

		assertEquals(0, intervals.get(wide).register());
		for (int index = 0; index < 4; index++) {
			final LSInterval interval = intervals.get(inputs.get(index).var());
			assertEquals("byte" + index + " must be saved before the wide write", -1,
			             interval.getSubInterval(9, true, false).register());
		}
	}

	@Test
	public void testSpillWhenOnlyTheLastByteOverlapsZ8() {
		final IRVar wide = new IRVar("wide", 0, VariableScope.function, Type.I16);
		final IRVar pointer = new IRVar("pointer", 1, VariableScope.function, Type.POINTER_U8);
		final IRVar byte0 = new IRVar("byte0", 2, VariableScope.function, Type.U8);
		final IRVar byte3 = new IRVar("byte3", 3, VariableScope.function, Type.U8);
		final LSInterval iByte0 = LSInterval.testVar(byte0, List.of(new LSRange(0, 8)), List.of(write(0), read(8)));
		final LSInterval iWide = LSInterval.testVar(wide, List.of(new LSRange(2, 20)), List.of(write(2), read(20)));
		final LSInterval iByte3 = LSInterval.testVar(byte3, List.of(new LSRange(4, 10)), List.of(write(4), read(10)));
		final LSInterval iPointer = LSInterval.testVar(pointer, List.of(new LSRange(6, 12)), List.of(write(6), read(12, LSUse.RegisterConstraint.EVEN_WORKING)));
		final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(toVarMap(iByte0, iWide, iByte3, iPointer),
		                                                             List.of(), 4, Z8_POINTER_INT_TYPE, LSAlgorithmLogger.DUMMY);

		// The pointer needs the even pair r2-r3, overlapping only r2 of wide's r1-r2.
		assertEquals(2, intervals.get(pointer).register());
		assertEquals(-1, intervals.get(wide).getSubInterval(7, true, false).register());
		assertEquals(-1, intervals.get(byte3).getSubInterval(7, true, false).register());
	}

	@Test
	public void testSpillingDoesNotSplitUnrelatedInactiveRegister() {
		final IRVar inactive = new IRVar("inactive", 0, VariableScope.function, Type.U8);
		final IRVar active = new IRVar("active", 1, VariableScope.function, Type.U8);
		final IRVar temporary = new IRVar("temporary", 2, VariableScope.function, Type.U8);
		final IRVar current = new IRVar("current", 3, VariableScope.function, Type.U8);
		final LSInterval iInactive = LSInterval.testVar(inactive, List.of(new LSRange(0, 4), new LSRange(12, 20)),
		                                                List.of(write(0), read(4), write(12), read(20)));
		final LSInterval iActive = LSInterval.testVar(active, List.of(new LSRange(2, 22)), List.of(write(2), read(22)));
		final LSInterval iTemporary = LSInterval.testVar(temporary, List.of(new LSRange(4, 8)), List.of(write(4), read(8)));
		final LSInterval iCurrent = LSInterval.testVar(current, List.of(new LSRange(6, 14)), List.of(write(6), read(14)));
		final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(toVarMap(iInactive, iActive, iTemporary, iCurrent),
		                                                             List.of(), 2, null, LSAlgorithmLogger.DUMMY);

		assertEquals(1, intervals.get(current).register());
		assertNull(intervals.get(inactive).getNextSplit());
	}

	@Test
	public void testSpilling1() {
		//                     a  b  one
		// 0: const one, 1     |  |   w
		// 2: add a, one       x  |   r
		// 4: sub b, one       |  x   r
		// 6: mul a, b         x  r
		// 8: move r0, a       r

		final IRVar varA = new IRVar("a", 0, VariableScope.parameter, Type.I16);
		final IRVar varB = new IRVar("b", 1, VariableScope.parameter, Type.I16);
		final IRVar var1 = new IRVar("one", 2, VariableScope.function, Type.I16);
		final LSInterval iA = LSInterval.testVar(varA, List.of(new LSRange(0, 8)),
		                                         List.of(write(2), write(6), read(8)));
		final LSInterval iB = LSInterval.testVar(varB, List.of(new LSRange(0, 6)),
		                                         List.of(write(4), read(6)));
		final LSInterval i1 = LSInterval.testVar(var1, List.of(new LSRange(0, 4)),
		                                         List.of(write(0), read(2), read(4)));
		final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(toVarMap(iA, iB, i1), List.of(), 2, null, LSAlgorithmLogger.DUMMY);
		assertEquals(3, intervals.size());

		// iA
		LSInterval split = assertInterval(0, 3, 0, intervals.get(varA));
		assertNotNull(split);
		split = assertInterval(3, 5, -1, split);
		assertNotNull(split);
		split = assertInterval(5, 8, 1, split);
		assertNull(split);

		// iB
		split = assertInterval(0, 3, -1, intervals.get(varB));
		assertNotNull(split);
		split = assertInterval(3, 6, 0, split);
		assertNull(split);

		// i1
		split = assertInterval(0, 4, 1, intervals.get(var1));
		assertNull(split);

		//    move r0(a), a
		// 0: const r1(one), 1
		// 2: add r0(a), r1(one)
		//    move a, r0(a)
		//    move r0(b), b  // parallel move!
		// 4: sub r0(b), r1(one)
		//    move r1(a), a
		// 6: mul r1(a), r0(b)
		// 8: move r0, r1(a)
	}

	@Test
	public void testSpilling2() {
		//                     a  b  one
		// 0: const one, 1     |  |   w
		// 2: add a, one       x  |   r
		// 4: const one, 1     |  |   w
		// 6: sub b, one       |  x   r
		// 8: add a, b         x  r

		final IRVar varA = new IRVar("a", 0, VariableScope.parameter, Type.I16);
		final IRVar varB = new IRVar("b", 1, VariableScope.parameter, Type.I16);
		final IRVar var1 = new IRVar("one", 2, VariableScope.function, Type.I16);
		final LSInterval iA = LSInterval.testVar(varA, List.of(new LSRange(0, 8)),
		                                         List.of(write(2), write(8)));
		final LSInterval iB = LSInterval.testVar(varB, List.of(new LSRange(0, 8)),
		                                         List.of(write(6), read(8)));
		final LSInterval i1 = LSInterval.testVar(var1, List.of(new LSRange(0, 6)),
		                                         List.of(write(0), read(2), write(4), read(6)));
		final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(toVarMap(iA, i1, iB), List.of(), 2, null, LSAlgorithmLogger.DUMMY);
		assertEquals(3, intervals.size());

		LSInterval split = assertInterval(0, 5, 0, intervals.get(varA));
		assertNotNull(split);
		split = assertInterval(5, 7, -1, split);
		assertNotNull(split);
		split = assertInterval(7, 8, 1, split);
		assertNull(split);

		// iB
		split = assertInterval(0, 5, -1, intervals.get(varB));
		assertNotNull(split);
		split = assertInterval(5, 8, 0, split);
		assertNull(split);

		// i1
		split = assertInterval(0, 6, 1, intervals.get(var1));
		assertNull(split);

		// move r0(a), a
		// 0: const r1(one), 1
		// 2: add r0(a), r1(one)
		// 4: const r1(one), 1
		// move a, r0(a)
		// move r0(b), b
		// 6: sub r0(b), r1(one)
		// move r1(a), a
		// 8: add r1(a), r0(b)
	}

	@Test
	public void testSpilling3() {
		//                    tmp  a   b   c
		//  0: const tmp = 1   w
		//  2: const a = 2     |   w
		//  4: a += tmp        r   x
		//  6: const b = 3         |   w
		//  8: const c = 4         |   |   w
		// 10: a += c              x   |   r
		// 12: a += b              x   r
		// 14: const tmp = 2   w   |
		// 16: a += tmp        r   x

		final IRVar varT = new IRVar("tmp", 0, VariableScope.function, Type.I16);
		final IRVar varA = new IRVar("a", 1, VariableScope.function, Type.I16);
		final IRVar varB = new IRVar("b", 2, VariableScope.function, Type.I16);
		final IRVar varC = new IRVar("c", 3, VariableScope.function, Type.I16);
		final LSInterval iT = LSInterval.testVar(varT, List.of(new LSRange(0, 4), new LSRange(14, 16)),
		                                         List.of(write(0), read(4), write(14), read(16)));
		final LSInterval iA = LSInterval.testVar(varA, List.of(new LSRange(2, 16)),
		                                         List.of(write(2), write(4), write(10), write(12), write(16)));
		final LSInterval iB = LSInterval.testVar(varB, List.of(new LSRange(6, 12)),
		                                         List.of(write(6), read(12)));
		final LSInterval iC = LSInterval.testVar(varC, List.of(new LSRange(8, 10)),
		                                         List.of(write(8), read(10)));
		final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(toVarMap(iT, iA, iB, iC), List.of(), 2, null, LSAlgorithmLogger.DUMMY);
		assertEquals(4, intervals.size());

		// iT
		LSInterval split = assertInterval(0, 16, 0, intervals.get(varT));
		assertNull(split);

		// iA
		split = assertInterval(2, 16, 1, intervals.get(varA));
		assertNull(split);

		// iB
		split = assertInterval(6, 8, 0, intervals.get(varB));
		assertNotNull(split);
		split = assertInterval(8, 11, -1, split);
		assertNotNull(split);
		split = assertInterval(11, 12, 0, split);
		assertNull(split);

		// iC
		split = assertInterval(8, 10, 0, intervals.get(varC));
		assertNull(split);
	}

	@Test
	public void testSpilling4() {
		//                    a   b   c   d
		//  0: const a, 1     w
		//  2: const b, 10    |   w
		//  4: add c, a, 1    r   |   w
		//  6: const d, 3         |   |   w
		//  8: add sum, c, d      |   r   r
		// 10: and a, d, 1    w   |       r
		// 12: lt flag, d, a  r   |       r
		// 14: if b               r
		final IRVar varA = new IRVar("a", 0, VariableScope.function, Type.I16);
		final IRVar varB = new IRVar("b", 1, VariableScope.function, Type.I16);
		final IRVar varC = new IRVar("c", 2, VariableScope.function, Type.I16);
		final IRVar varD = new IRVar("d", 3, VariableScope.function, Type.I16);
		final LSInterval iA = LSInterval.testVar(varA, List.of(new LSRange(0, 4), new LSRange(10, 12)),
		                                         List.of(write(0), read(4), write(10), read(12)));
		final LSInterval iB = LSInterval.testVar(varB, List.of(new LSRange(2, 14)),
		                                         List.of(write(2), read(14)));
		final LSInterval iC = LSInterval.testVar(varC, List.of(new LSRange(4, 8)),
		                                         List.of(write(4), read(8)));
		final LSInterval iD = LSInterval.testVar(varD, List.of(new LSRange(6, 12)),
		                                         List.of(write(6), read(8), read(12)));
		final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(toVarMap(iA, iB, iC, iD), List.of(), 2, null, LSAlgorithmLogger.DUMMY);
		assertEquals(4, intervals.size());

		// iA
		LSInterval split = assertInterval(0, 12, 0, intervals.get(varA));
		assertNull(split);

		// iB
		split = assertInterval(2, 6, 1, intervals.get(varB));
		assertNotNull(split);
		split = assertInterval(6, 13, -1, split);
		assertNotNull(split);
		split = assertInterval(13, 14, 0, split);
		assertNull(split);

		// iC
		split = assertInterval(4, 8, 0, intervals.get(varC));
		assertNull(split);

		// iD
		split = assertInterval(6, 12, 1, intervals.get(varD));
		assertNull(split);
	}

	@Test
	public void testPrefersLowestFittingZ8RegisterPair() {
		final IRVar pointer = new IRVar("pointer", 0, VariableScope.function, Type.POINTER_U8);
		final LSInterval interval = LSInterval.testVar(pointer, List.of(new LSRange(0, 10)), List.of(write(0, LSUse.RegisterConstraint.EVEN_WORKING), read(10, LSUse.RegisterConstraint.EVEN_WORKING)));
		final List<LSInterval> fixedIntervals = List.of(
				LSInterval.testFixed(0, List.of(new LSRange(4))),
				LSInterval.testFixed(3, List.of(new LSRange(4))),
				LSInterval.testFixed(5, List.of(new LSRange(14)))
		);
		final Map<IRVar, LSInterval> varMap = toVarMap(interval);

		// r1/r2 starts at an odd register. r4/r5 is the first even pair that fits.
		final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(varMap, fixedIntervals, 8, Z8_POINTER_INT_TYPE, LSAlgorithmLogger.DUMMY);
		assertNull(assertInterval(0, 10, 4, intervals.get(pointer)));
	}

	@Test
	public void testFreePointerPrefersEvenRegisterZ8() {
		// A free pointer has no even-required use, so it is PREFER_EVEN rather than EVEN.
		// With r0 occupied it must still take the even r2 instead of the odd r1, so that it
		// can coalesce with an adjacent even piece instead of forcing a move.
		final IRVar pointer = new IRVar("pointer", 0, VariableScope.function, Type.POINTER_U8);
		final LSInterval interval = LSInterval.testVar(pointer, List.of(new LSRange(0, 10)),
		                                                List.of(write(0), read(10)));
		final List<LSInterval> fixedIntervals = List.of(LSInterval.testFixed(0, List.of(new LSRange(0, 10))));
		final Map<IRVar, LSInterval> varMap = toVarMap(interval);

		final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(varMap, fixedIntervals, 4, Z8_POINTER_INT_TYPE, LSAlgorithmLogger.DUMMY);
		assertNull(assertInterval(0, 10, 2, intervals.get(pointer)));
	}

	@Test
	public void testFreePointerFallsBackToOddZ8() {
		// When no even start fits, a free pointer falls back to an odd start instead of failing.
		final IRVar pointer = new IRVar("pointer", 0, VariableScope.function, Type.POINTER_U8);
		final LSInterval interval = LSInterval.testVar(pointer, List.of(new LSRange(0, 10)),
		                                                List.of(write(0), read(10)));
		// Every even pair (r0/r1, r2/r3, r4/r5) is blocked, but the odd pair r3/r4 is free,
		// so the free pointer must fall back to the odd start r3.
		final List<LSInterval> fixedIntervals = List.of(
				LSInterval.testFixed(0, List.of(new LSRange(0, 10))),
				LSInterval.testFixed(1, List.of(new LSRange(0, 10))),
				LSInterval.testFixed(2, List.of(new LSRange(0, 10))),
				LSInterval.testFixed(5, List.of(new LSRange(0, 10)))
		);
		final Map<IRVar, LSInterval> varMap = toVarMap(interval);

		final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(varMap, fixedIntervals, 6, Z8_POINTER_INT_TYPE, LSAlgorithmLogger.DUMMY);
		assertNull(assertInterval(0, 10, 3, intervals.get(pointer)));
	}

	@Test
	public void testFreePointerFallsBackToOddWhenEvenTakenZ8() {
		// A live EVEN interval and a PREFER_EVEN (free pointer) overlap and both want an even
		// start. The EVEN one must win the even pair, forcing the free pointer to fall back to
		// an odd start instead of spilling.
		final IRVar even = new IRVar("even", 0, VariableScope.function, Type.POINTER_U8);
		final IRVar prefer = new IRVar("prefer", 1, VariableScope.function, Type.POINTER_U8);
		// even has an even-required use, so it must take an even pair.
		final LSInterval iEven = LSInterval.testVar(even, List.of(new LSRange(0, 10)),
		                                              List.of(write(0, LSUse.RegisterConstraint.EVEN_WORKING), read(10, LSUse.RegisterConstraint.EVEN_WORKING)));
		// prefer has no even-required use, so it is PREFER_EVEN and may fall back to an odd start.
		final LSInterval iPrefer = LSInterval.testVar(prefer, List.of(new LSRange(0, 10)),
		                                                List.of(write(0), read(10)));
		// Block the remaining even pairs r2/r3 and r4/r5; the odd pair r3/r4 stays free.
		final List<LSInterval> fixedIntervals = List.of(
				LSInterval.testFixed(2, List.of(new LSRange(0, 10))),
				LSInterval.testFixed(5, List.of(new LSRange(0, 10)))
		);
		// even is inserted first, so it claims r0/r1 before prefer is placed.
		final Map<IRVar, LSInterval> varMap = toVarMap(iEven, iPrefer);

		final Map<IRVar, LSInterval> intervals = LSAlgorithm.perform(varMap, fixedIntervals, 6, Z8_POINTER_INT_TYPE, LSAlgorithmLogger.DUMMY);
		// even wins the even pair r0/r1; the free pointer falls back to the odd pair r3/r4.
		assertNull(assertInterval(0, 10, 0, intervals.get(even)));
		assertNull(assertInterval(0, 10, 3, intervals.get(prefer)));
	}

	@Test
	public void testZ8RegisterHintMustFitWholePair() {
		final IRVar pointer = new IRVar("pointer", 0, VariableScope.function, Type.POINTER_U8);
		final LSInterval interval = LSInterval.testVar(pointer, List.of(new LSRange(0, 10)), List.of(write(0, LSUse.RegisterConstraint.EVEN_WORKING), read(10, LSUse.RegisterConstraint.EVEN_WORKING)));
		interval.setRegisterHint(2);
		final Map<IRVar, LSInterval> varMap = toVarMap(interval);

		final Map<IRVar, LSInterval> withUsableHint = LSAlgorithm.perform(varMap, List.of(), 4, Z8_POINTER_INT_TYPE, LSAlgorithmLogger.DUMMY);
		assertNull(assertInterval(0, 10, 2, withUsableHint.get(pointer)));

		final List<LSInterval> fixedIntervals = List.of(LSInterval.testFixed(3, List.of(new LSRange(4))));
		final Map<IRVar, LSInterval> withBlockedHint = LSAlgorithm.perform(varMap, fixedIntervals, 4, Z8_POINTER_INT_TYPE, LSAlgorithmLogger.DUMMY);
		assertNull(assertInterval(0, 10, 0, withBlockedHint.get(pointer)));
	}

	private Map<IRVar, LSInterval> toVarMap(LSInterval... intervals) {
		final Map<IRVar, LSInterval> varToInterval = new LinkedHashMap<>();
		for (LSInterval interval : intervals) {
			varToInterval.put(interval.var(), interval);
		}
		return varToInterval;
	}

	@Nullable
	private LSInterval assertInterval(int expectedFrom, int expectedTo, int expectedRegister, LSInterval interval) {
		assertEquals(expectedFrom, interval.getFrom());
		assertEquals(expectedTo, interval.getTo());
		assertEquals(expectedRegister, interval.register());
		return interval.getNextSplit();
	}

	@NotNull
	private static LSAlgorithm.RegisterPositions createPos(List<Integer> minPositions) {
		final LSAlgorithm.RegisterPositions positions = new LSAlgorithm.RegisterPositions(minPositions.size());
		for (int i = 0; i < minPositions.size(); i++) {
			final int minPos = minPositions.get(i);
			positions.setMinPos(minPos, i, 1);
		}
		return positions;
	}
}
