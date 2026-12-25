package com.regnis.tinyc.linearscanregalloc;

import org.junit.*;

import static com.regnis.tinyc.linearscanregalloc.LSUse.RegisterConstraint.*;
import static org.junit.Assert.*;

/**
 * @author Thomas Singer
 */
public class LSUseTest {

	@Test
	public void testCombineKeepsStrongerConstraint() {
		assertEquals(NONE, NONE.combine(NONE));
		assertEquals(WORKING, NONE.combine(WORKING));
		assertEquals(WORKING, WORKING.combine(NONE));
		assertEquals(EVEN_WORKING, NONE.combine(EVEN_WORKING));
		assertEquals(EVEN_WORKING, EVEN_WORKING.combine(NONE));
		assertEquals(WORKING, WORKING.combine(WORKING));
		assertEquals(EVEN_WORKING, WORKING.combine(EVEN_WORKING));
		assertEquals(EVEN_WORKING, EVEN_WORKING.combine(WORKING));
		assertEquals(EVEN_WORKING, EVEN_WORKING.combine(EVEN_WORKING));
	}

	@Test
	public void testIsStrongerThan() {
		assertTrue(WORKING.isStrongerThan(NONE));
		assertTrue(EVEN_WORKING.isStrongerThan(NONE));
		assertTrue(EVEN_WORKING.isStrongerThan(WORKING));
		assertFalse(NONE.isStrongerThan(WORKING));
		assertFalse(WORKING.isStrongerThan(EVEN_WORKING));
		assertFalse(NONE.isStrongerThan(NONE));
		assertFalse(WORKING.isStrongerThan(WORKING));
		assertFalse(EVEN_WORKING.isStrongerThan(EVEN_WORKING));
	}
}
