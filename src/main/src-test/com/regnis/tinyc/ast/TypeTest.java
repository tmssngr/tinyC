package com.regnis.tinyc.ast;

import org.junit.*;

import static org.junit.Assert.assertEquals;

/**
 * @author Thomas Singer
 */
public class TypeTest {

	@Test
	public void testIntegerTypeFor() {
		assertEquals(Type.I32, Type.integerTypeFor(Integer.MIN_VALUE));
		assertEquals(Type.I32, Type.integerTypeFor(-32769));
		assertEquals(Type.I16, Type.integerTypeFor(-32768));
		assertEquals(Type.I16, Type.integerTypeFor(-129));
		assertEquals(Type.I16, Type.integerTypeFor(-128));
		assertEquals(Type.I16, Type.integerTypeFor(-1));
		assertEquals(Type.U8, Type.integerTypeFor(0));
		assertEquals(Type.U8, Type.integerTypeFor(128));
		assertEquals(Type.U8, Type.integerTypeFor(255));
		assertEquals(Type.I16, Type.integerTypeFor(256));
		assertEquals(Type.I16, Type.integerTypeFor(32767));
		assertEquals(Type.I32, Type.integerTypeFor(32768));
		assertEquals(Type.I32, Type.integerTypeFor(Integer.MAX_VALUE));
	}

	@Test
	public void testIntegerSizes() {
		assertEquals(1, Type.getSize(Type.U8, Type.I64));
		assertEquals(2, Type.getSize(Type.I16, Type.I64));
		assertEquals(4, Type.getSize(Type.I32, Type.I64));
		assertEquals(8, Type.getSize(Type.I64, Type.I64));
	}
}