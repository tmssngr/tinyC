package com.regnis.tinyc;

import com.regnis.tinyc.ast.*;

import java.util.*;

import org.jetbrains.annotations.*;
import org.junit.*;

/**
 * @author Thomas Singer
 */
public class ParserTest {

	public static final String SNIPPET_STATEMENTS_FOLLOW_RETURN = """
			void f1() {
			  i16 a = 1;
			  return;
			  a = 2;
			}
			void f2() {
			  i16 a = 1;
			  {
			    return;
			    a = 2;
			  }
			  a = 3;
			}
			""";

	public static void assertEquals(@NotNull Program expectedProgram, @NotNull Program currentProgram) {
		assertEquals(expectedProgram.globalVars(), currentProgram.globalVars());
		TestUtils.assertEquals(expectedProgram.functions(), currentProgram.functions(),
		                       ParserTest::assertEquals);
		TestUtils.assertEquals(expectedProgram.globalVariables(), currentProgram.globalVariables(),
		                       Assert::assertEquals);
		TestUtils.assertEquals(expectedProgram.stringLiterals(), currentProgram.stringLiterals(),
		                       Assert::assertEquals);
		Assert.assertEquals(expectedProgram, currentProgram);
	}

	public static Location loc(int line, int column) {
		return new Location(line, column);
	}

	@Test
	public void testDeclaration() {
		assertEquals(new Program(List.of(), List.of(
				             new StmtVarDeclaration("u8", "foo", null,
				                                    loc(0, 0))
		             ), List.of(), List.of(), List.of()),
		             parseProgram("u8 foo;"));

		assertEquals(new Program(List.of(), List.of(
				             new StmtVarDeclaration("u8", "foo", null,
				                                    loc(0, 0))
		             ), List.of(), List.of(), List.of()),
		             parseProgram("u8 foo"));

		assertEquals(new StmtVarDeclaration("u8", "foo", null,
		                                    locS(0, 0)),
		             parseStatement("u8 foo;"));

		assertEquals(new StmtVarDeclaration("u8", "foo", null,
		                                    locS(0, 0)),
		             parseStatement("u8 foo"));

		assertEquals(new StmtVarDeclaration("u8", "foo", intLit(1, locS(0, 9)),
		                                    locS(0, 0)),
		             parseStatement("u8 foo = 1;"));

		assertEquals(new StmtVarDeclaration("u8", "foo", intLit(1, locS(0, 9)),
		                                    locS(0, 0)),
		             parseStatement("u8 foo = 1"));

		assertEquals(new StmtVarDeclaration("u8", "foo", intLit(1, locS(1, 0)),
		                                    locS(0, 0)),
		             parseStatement("""
				                            u8 foo =
				                            1"""));

		assertEquals(new StmtVarDeclaration("i16", "foo", new ExprBinary(ExprBinary.Op.Add,
		                                                                 intLit(1, locS(1, 12)),
		                                                                 intLit(2, locS(1, 16)),
		                                                                 locS(1, 14)),
		                                    locS(1, 2)),
		             parseStatement("\n  i16 foo = 1 + 2;"));

		assertEquals(new StmtVarDeclaration("i16", "foo", new ExprBinary(ExprBinary.Op.Add,
		                                                                 intLit(1, locS(1, 12)),
		                                                                 intLit(2, locS(1, 16)),
		                                                                 locS(1, 14)),
		                                    locS(1, 2)),
		             parseStatement("\n  i16 foo = 1 + 2"));

		assertEquals(new StmtVarDeclaration("i16", "foo", new ExprBinary(ExprBinary.Op.Add,
		                                                                 intLit(1, locS(0, 12)),
		                                                                 intLit(2, locS(1, 2)),
		                                                                 locS(0, 14)),
		                                    locS(0, 2)),
		             parseStatement("""
				                              i16 foo = 1 +
				                              2
				                            """));

		assertEquals(new StmtVarDeclaration("u16", "foo", new ExprBinary(ExprBinary.Op.Add,
		                                                                 new ExprBinary(ExprBinary.Op.Add,
		                                                                                intLit(1, locS(0, 10)),
		                                                                                intLit(2, locS(0, 14)),
		                                                                                locS(0, 12)),
		                                                                 intLit(3, locS(0, 18)),
		                                                                 locS(0, 16)),
		                                    locS(0, 0)),
		             parseStatement("u16 foo = 1 + 2 + 3;"));

		assertEquals(new StmtVarDeclaration("u16", "foo", new ExprBinary(ExprBinary.Op.Add,
		                                                                 new ExprBinary(ExprBinary.Op.Add,
		                                                                                intLit(1, locS(0, 10)),
		                                                                                intLit(2, locS(0, 14)),
		                                                                                locS(0, 12)),
		                                                                 intLit(3, locS(0, 18)),
		                                                                 locS(0, 16)),
		                                    locS(0, 0)),
		             parseStatement("u16 foo = 1 + 2 + 3"));

		assertEquals(new StmtVarDeclaration("i16", "foo", new ExprBinary(ExprBinary.Op.Add,
		                                                                 new ExprBinary(ExprBinary.Op.Sub,
		                                                                                intLit(1, locS(0, 10)),
		                                                                                intLit(2, locS(0, 14)),
		                                                                                locS(0, 12)),
		                                                                 intLit(3, locS(0, 18)),
		                                                                 locS(0, 16)),
		                                    locS(0, 0)),
		             parseStatement("i16 foo = 1 - 2 + 3;"));

		assertEquals(new StmtVarDeclaration("i16", "foo", new ExprBinary(ExprBinary.Op.Add,
		                                                                 new ExprBinary(ExprBinary.Op.Sub,
		                                                                                intLit(1, locS(0, 10)),
		                                                                                intLit(2, locS(0, 14)),
		                                                                                locS(0, 12)),
		                                                                 intLit(3, locS(0, 18)),
		                                                                 locS(0, 16)),
		                                    locS(0, 0)),
		             parseStatement("i16 foo = 1 - 2 + 3"));

		assertEquals(new StmtVarDeclaration("i16", "foo", new ExprIntLiteral(-2, locS(0, 10)),
		                                    locS(0, 0)),
		             parseStatement("i16 foo = -2;"));

		assertEquals(new StmtVarDeclaration("i16", "foo", new ExprIntLiteral(-2, locS(0, 10)),
		                                    locS(0, 0)),
		             parseStatement("i16 foo = -2"));

		assertEquals(new StmtVarDeclaration("i16", "foo", new ExprIntLiteral(-2, locS(0, 10)),
		                                    locS(0, 0)),
		             parseStatement("i16 foo = -\n2"));

		assertEquals(new StmtVarDeclaration("i16", "foo", new ExprBinary(ExprBinary.Op.Sub,
		                                                                 new ExprVarAccess("a", locS(0, 10)),
		                                                                 intLit(2, locS(0, 12)),
		                                                                 locS(0, 11)),
		                                    locS(0, 0)),
		             parseStatement("i16 foo = a-2;"));

		assertEquals(new StmtVarDeclaration("i16", "foo", new ExprBinary(ExprBinary.Op.Sub,
		                                                                 new ExprVarAccess("a", locS(0, 10)),
		                                                                 intLit(2, locS(0, 12)),
		                                                                 locS(0, 11)),
		                                    locS(0, 0)),
		             parseStatement("i16 foo = a-2"));

		assertEquals(new StmtVarDeclaration("i16*", "foo", new ExprVarAccess("bar", locS(0, 11)),
		                                    locS(0, 0)),
		             parseStatement("i16* foo = bar;"));

		assertEquals(new StmtVarDeclaration("i16*", "foo", new ExprVarAccess("bar", locS(0, 11)),
		                                    locS(0, 0)),
		             parseStatement("i16* foo = bar"));

		assertEquals(new StmtVarDeclaration("u8*", "text", new ExprStringLiteral("hello", -1, locS(0, 11)),
		                                    locS(0, 0)),
		             parseStatement("u8* text = \"hello\";"));

		assertEquals(new StmtVarDeclaration("u8*", "text", new ExprStringLiteral("hello", -1, locS(0, 11)),
		                                    locS(0, 0)),
		             parseStatement("u8* text = \"hello\""));

		assertEquals(new StmtVarDeclaration("u8*", "text", new ExprStringLiteral("hello", -1, locS(1, 0)),
		                                    locS(0, 0)),
		             parseStatement("u8* text =\n\"hello\""));

		testIllegalStatement(Messages.expectedStatementOrClosingBrace(), locS(1, 0),
		                     """
				                     i16 foo = 1
				                     + 2""");
	}

	@Test
	public void testAssignment() {
		assertEquals(assignStmt(new ExprVarAccess("foo", locS(0, 0)),
		                        new ExprVarAccess("bar", locS(0, 6)),
		                        locS(0, 4)),
		             parseStatement("foo = bar;"));

		assertEquals(assignStmt(new ExprVarAccess("foo", locS(0, 0)),
		                        new ExprVarAccess("bar", locS(0, 6)),
		                        locS(0, 4)),
		             parseStatement("foo = bar"));

		assertEquals(assignStmt(new ExprVarAccess("foo", locS(0, 0)),
		                        new ExprVarAccess("bar", locS(1, 2)),
		                        locS(0, 4)),
		             parseStatement("""
				                            foo =
				                              bar"""));

		assertEquals(assignStmt(new ExprVarAccess("foo", locS(0, 0)),
		                        new ExprBinary(ExprBinary.Op.Sub,
		                                       new ExprBinary(ExprBinary.Op.Add,
		                                                      intLit(1, locS(0, 6)),
		                                                      intLit(2, locS(0, 10)),
		                                                      locS(0, 8)),
		                                       intLit(3, locS(0, 14)),
		                                       locS(0, 12)),
		                        locS(0, 4)),
		             parseStatement("foo = 1 + 2 - 3;"));

		assertEquals(assignStmt(new ExprVarAccess("foo", locS(0, 0)),
		                        new ExprBinary(ExprBinary.Op.Add,
		                                       new ExprBinary(ExprBinary.Op.Multiply,
		                                                      intLit(1, locS(0, 6)),
		                                                      intLit(3, locS(0, 10)),
		                                                      locS(0, 8)),
		                                       new ExprBinary(ExprBinary.Op.Multiply,
		                                                      intLit(2, locS(0, 14)),
		                                                      intLit(4, locS(0, 18)),
		                                                      locS(0, 16)),
		                                       locS(0, 12)),
		                        locS(0, 4)),
		             parseStatement("foo = 1 * 3 + 2 * 4;"));

		assertEquals(assignStmt(new ExprVarAccess("foo", locS(0, 0)),
		                        new ExprBinary(ExprBinary.Op.Add,
		                                       new ExprBinary(ExprBinary.Op.Multiply,
		                                                      intLit(1, locS(0, 6)),
		                                                      intLit(3, locS(0, 10)),
		                                                      locS(0, 8)),
		                                       new ExprBinary(ExprBinary.Op.Multiply,
		                                                      intLit(2, locS(0, 14)),
		                                                      intLit(4, locS(0, 18)),
		                                                      locS(0, 16)),
		                                       locS(0, 12)),
		                        locS(0, 4)),
		             parseStatement("foo = 1 * 3 + 2 * 4"));

		assertEquals(assignStmt(new ExprVarAccess("foo", locS(0, 0)),
		                        new ExprBinary(ExprBinary.Op.Add,
		                                       new ExprBinary(ExprBinary.Op.Multiply,
		                                                      intLit(1, locS(0, 6)),
		                                                      intLit(3, locS(0, 10)),
		                                                      locS(0, 8)),
		                                       new ExprBinary(ExprBinary.Op.Multiply,
		                                                      intLit(2, locS(1, 0)),
		                                                      intLit(4, locS(1, 4)),
		                                                      locS(1, 2)),
		                                       locS(0, 12)),
		                        locS(0, 4)),
		             parseStatement("foo = 1 * 3 +\n2 * 4"));

		assertEquals(assignStmt(new ExprVarAccess("foo", locS(0, 0)),
		                        new ExprBinary(ExprBinary.Op.Gt,
		                                       new ExprBinary(ExprBinary.Op.Add,
		                                                      intLit(1, locS(0, 6)),
		                                                      intLit(3, locS(0, 10)),
		                                                      locS(0, 8)),
		                                       new ExprBinary(ExprBinary.Op.Multiply,
		                                                      intLit(2, locS(0, 14)),
		                                                      intLit(4, locS(0, 18)),
		                                                      locS(0, 16)),
		                                       locS(0, 12)),
		                        locS(0, 4)),
		             parseStatement("foo = 1 + 3 > 2 * 4;"));

		assertEquals(assignStmt(new ExprVarAccess("foo", locS(0, 0)),
		                        new ExprBinary(ExprBinary.Op.Multiply,
		                                       intLit(2, locS(0, 6)),
		                                       new ExprBinary(ExprBinary.Op.Add,
		                                                      new ExprVarAccess("bar", locS(0, 11)),
		                                                      intLit(1, locS(0, 17)),
		                                                      locS(0, 15)),
		                                       locS(0, 8)),
		                        locS(0, 4)),
		             parseStatement("foo = 2 * (bar + 1);"));

		assertEquals(assignStmt(new ExprVarAccess("foo", locS(0, 0)),
		                        new ExprBinary(ExprBinary.Op.Multiply,
		                                       intLit(2, locS(0, 6)),
		                                       new ExprBinary(ExprBinary.Op.Add,
		                                                      new ExprVarAccess("bar", locS(0, 11)),
		                                                      intLit(1, locS(0, 17)),
		                                                      locS(0, 15)),
		                                       locS(0, 8)),
		                        locS(0, 4)),
		             parseStatement("foo = 2 * (bar + 1)"));

		assertEquals(assignStmt(new ExprUnary(ExprUnary.Op.Deref,
		                                      new ExprVarAccess("foo", locS(0, 1)),
		                                      locS(0, 0)),
		                        new ExprVarAccess("bar", locS(0, 7)),
		                        locS(0, 5)),
		             parseStatement("*foo = bar;"));

		assertEquals(assignStmt(new ExprUnary(ExprUnary.Op.Deref,
		                                      new ExprVarAccess("foo", locS(0, 1)),
		                                      locS(0, 0)),
		                        new ExprVarAccess("bar", locS(0, 7)),
		                        locS(0, 5)),
		             parseStatement("*foo = bar"));

		assertEquals(assignStmt(new ExprUnary(ExprUnary.Op.Deref,
		                                      new ExprBinary(ExprBinary.Op.Add,
		                                                     new ExprVarAccess("foo", locS(0, 2)),
		                                                     intLit(2, locS(0, 8)),
		                                                     locS(0, 6)),
		                                      locS(0, 0)),
		                        new ExprVarAccess("bar", locS(0, 13)),
		                        locS(0, 11)),
		             parseStatement("*(foo + 2) = bar;"));

		assertEquals(assignStmt(new ExprVarAccess("text", locS(0, 0)),
		                        new ExprStringLiteral("hello", -1, locS(0, 7)),
		                        locS(0, 5)),
		             parseStatement("text = \"hello\";"));

		assertEquals(assignStmt(new ExprVarAccess("text", locS(0, 0)),
		                        new ExprStringLiteral("hello", -1, locS(0, 7)),
		                        locS(0, 5)),
		             parseStatement("text = \"hello\""));

		testIllegalStatement(Messages.expectedExpression(), locS(0, 11),
		                     """
				                     foo = 2 * (
				                       bar + 1)""");

		testIllegalStatement(Messages.expectedStatementOrClosingBrace(), locS(1, 2),
		                     """
				                     foo = 2 * 3
				                       + 1""");
	}

	@Test
	public void testModifyAssign() {
		final List<Pair<ExprBinary.Op, String>> operands = List.of(
				new Pair<>(ExprBinary.Op.Add, "+="),
				new Pair<>(ExprBinary.Op.Sub, "-="),
				new Pair<>(ExprBinary.Op.Multiply, "*="),
				new Pair<>(ExprBinary.Op.Divide, "/="),
				new Pair<>(ExprBinary.Op.Mod, "%="),
				new Pair<>(ExprBinary.Op.And, "&="),
				new Pair<>(ExprBinary.Op.Or, "|="),
				new Pair<>(ExprBinary.Op.Xor, "^="),
				new Pair<>(ExprBinary.Op.ShiftLeft, "<<="),
				new Pair<>(ExprBinary.Op.ShiftRight, ">>=")
		);
		for (Pair<ExprBinary.Op, String> operand : operands) {
			final ExprBinary.Op op = operand.first();
			final String s = operand.second();
			final int length = s.length();
			assertEquals(assignStmt(new ExprVarAccess("foo", locS(0, 0)),
			                        new ExprBinary(op,
			                                       new ExprVarAccess("foo", locS(0, 0)),
			                                       new ExprVarAccess("bar", locS(0, 5 + length)),
			                                       locS(0, 4)),
			                        locS(0, 4)),
			             parseStatement("foo " + s + " bar"));

			assertEquals(assignStmt(new ExprUnary(ExprUnary.Op.Deref,
			                                      new ExprVarAccess("foo", locS(0, 1)),
			                                      locS(0, 0)),
			                        new ExprBinary(op,
			                                       new ExprUnary(ExprUnary.Op.Deref,
			                                                     new ExprVarAccess("foo", locS(0, 1)),
			                                                     locS(0, 0)),
			                                       new ExprVarAccess("bar", locS(0, 6 + length)),
			                                       locS(0, 5)),
			                        locS(0, 5)),
			             parseStatement("*foo " + s + " bar"));
		}
	}

	@Test
	public void testCompound() {
		assertEquals(new StmtCompound(List.of(
				             new StmtVarDeclaration("u16", "foo", intLit(10, locS(1, 10)),
				                                    locS(1, 0)),
				             new StmtVarDeclaration("u8", "bar", intLit(20, locS(2, 9)),
				                                    locS(2, 0))
		             ), locS(0, 0)),
		             parseStatement("""
				                            {
				                            u16 foo = 10;
				                            u8 bar = 20;
				                            }"""));

		assertEquals(new StmtCompound(List.of(
				             new StmtVarDeclaration("u16", "foo", intLit(10, locS(1, 10)),
				                                    locS(1, 0)),
				             new StmtVarDeclaration("u8", "bar", intLit(20, locS(2, 9)),
				                                    locS(2, 0))
		             ), locS(0, 0)),
		             parseStatement("""
				                            {
				                            u16 foo = 10
				                            u8 bar = 20
				                            }"""));
	}

	@Test
	public void testCall() {
		assertEquals(new StmtExpr(new ExprFuncCall("print",
		                                           List.of(
				                                           new ExprIntLiteral(1, locS(0, 6))
		                                           ),
		                                           locS(0, 0))),
		             parseStatement("print(1);"));

		assertEquals(new StmtExpr(new ExprFuncCall("print",
		                                           List.of(
				                                           new ExprIntLiteral(1, locS(0, 6))
		                                           ),
		                                           locS(0, 0))),
		             parseStatement("print(1)"));

		testIllegalStatement(Messages.expected(", or )"), locS(0, 7),
		                     """
				                     print(1
				                     + 2)""");
	}

	@Test
	public void testIf() {
		assertEquals(new StmtIf(new ExprBinary(ExprBinary.Op.Lt,
		                                       intLit(1, locS(0, 4)),
		                                       intLit(2, locS(0, 8)),
		                                       locS(0, 6)),
		                        List.of(printStmt(intLit(1, locS(1, 8)),
		                                          locS(1, 2))),
		                        List.of(printStmt(intLit(2, locS(4, 8)),
		                                          locS(4, 2))),
		                        locS(0, 0)
		             ),
		             parseStatement("""
				                            if (1 < 2) {
				                              print(1);
				                            }
				                            else {
				                              print(2);
				                            }"""));
		assertEquals(new StmtIf(new ExprBinary(ExprBinary.Op.Lt,
		                                       intLit(1, locS(0, 3)),
		                                       intLit(2, locS(0, 7)),
		                                       locS(0, 5)),
		                        List.of(printStmt(intLit(1, locS(1, 8)),
		                                          locS(1, 2))),
		                        List.of(printStmt(intLit(2, locS(4, 8)),
		                                          locS(4, 2))),
		                        locS(0, 0)
		             ),
		             parseStatement("""
				                            if 1 < 2 {
				                              print(1)
				                            }
				                            else {
				                              print(2)
				                            }"""));

		assertEquals(new StmtIf(new ExprVarAccess("value", locS(0, 4)),
		                        List.of(),
		                        List.of(),
		                        locS(0, 0)),
		             parseStatement("""
				                            if (value) {
				                            }
				                            """));

		assertEquals(new StmtIf(new ExprVarAccess("value", locS(0, 4)),
		                        List.of(
				                        new StmtExpr(new ExprFuncCall("print1", List.of(), locS(1, 4)))
		                        ),
		                        List.of(
				                        new StmtIf(new ExprVarAccess("value2", locS(3, 9)),
				                                   List.of(
						                                   new StmtExpr(new ExprFuncCall("print2", List.of(), locS(4, 4)))
				                                   ),
				                                   List.of(

				                                   ),
				                                   locS(3, 5))
		                        ),
		                        locS(0, 0)),
		             parseStatement("""
				                            if (value) {
				                                print1();
				                            }
				                            else if (value2) {
				                                print2();
				                            }
				                            """));

		assertEquals(new StmtCompound(List.of(
				             new StmtIf(new ExprBinary(ExprBinary.Op.Gt,
				                                       new ExprVarAccess("i", locS(1, 6)),
				                                       intLit(0, locS(1, 10)),
				                                       locS(1, 8)),
				                        List.of(
						                        new StmtIf(new ExprBinary(ExprBinary.Op.Gt,
						                                                  new ExprVarAccess("i", locS(2, 8)),
						                                                  intLit(9, locS(2, 12)),
						                                                  locS(2, 10)),
						                                   List.of(
								                                   new StmtExpr(new ExprFuncCall("print1", List.of(), locS(3, 6)))
						                                   ),
						                                   List.of(
								                                   new StmtExpr(new ExprFuncCall("print2", List.of(), locS(6, 6)))
						                                   ),
						                                   locS(2, 4))
				                        ), List.of(), locS(1, 2))
		             ), locS(0, 0)),
		             parseStatement("""
				                            {
				                              if (i > 0) {
				                                if (i > 9) {
				                                  print1();
				                                }
				                                else {
				                                  print2();
				                                }
				                              }
				                            }"""));

		assertEquals(new StmtIf(new ExprBinary(ExprBinary.Op.Equals,
		                                       new ExprBinary(ExprBinary.Op.And,
		                                                      new ExprVarAccess("i", locS(0, 4)),
		                                                      new ExprIntLiteral(15, locS(0, 8)),
		                                                      locS(0, 6)),
		                                       new ExprIntLiteral(0, locS(0, 16)),
		                                       locS(0, 13)),
		                        List.of(), List.of(), locS(0, 0)),
		             parseStatement("""
				                            if (i & 0xF) == 0 {
				                            }
				                            """));

		testIllegalStatement(Messages.expected(")"), locS(0, 10),
		                     """
				                     if (i == 0
				                        || i == 2) {
				                     }""");

		testIllegalStatement(Messages.expected("{"), locS(0, 9),
		                     """
				                     if i == 0
				                        || i == 2 {
				                     }""");
	}

	@Test
	public void testWhile() {
		assertEquals(new StmtCompound(List.of(
				new StmtVarDeclaration("u16", "i", intLit(5, locS(1, 8)),
				                       locS(1, 0)),
				new StmtLoop(new ExprBinary(ExprBinary.Op.Gt,
				                            new ExprVarAccess("i", locS(2, 7)),
				                            intLit(0, locS(2, 11)),
				                            locS(2, 9)),
				             List.of(
						             printStmt(new ExprVarAccess("i", locS(3, 8)),
						                       locS(3, 2)),
						             assignStmt(new ExprVarAccess("i", locS(4, 2)),
						                        new ExprBinary(ExprBinary.Op.Sub,
						                                       new ExprVarAccess("i", locS(4, 6)),
						                                       intLit(1, locS(4, 10)),
						                                       locS(4, 8)),
						                        locS(4, 4))
				             ),
				             List.of(),
				             locS(2, 0)
				)
		), locS(0, 0)), parseStatement("""
				                   {
				                   u16 i = 5;
				                   while (i > 0) {
				                     print(i);
				                     i = i - 1;
				                   }
				                   }"""));

		assertEquals(new StmtCompound(List.of(
				new StmtVarDeclaration("u16", "i", intLit(5, locS(1, 8)),
				                       locS(1, 0)),
				new StmtLoop(new ExprBinary(ExprBinary.Op.Gt,
				                            new ExprVarAccess("i", locS(2, 6)),
				                            intLit(0, locS(2, 10)),
				                            locS(2, 8)),
				             List.of(
						             printStmt(new ExprVarAccess("i", locS(3, 8)),
						                       locS(3, 2)),
						             assignStmt(new ExprVarAccess("i", locS(4, 2)),
						                        new ExprBinary(ExprBinary.Op.Sub,
						                                       new ExprVarAccess("i", locS(4, 6)),
						                                       intLit(1, locS(4, 10)),
						                                       locS(4, 8)),
						                        locS(4, 4))
				             ),
				             List.of(),
				             locS(2, 0)
				)
		), locS(0, 0)), parseStatement("""
				                   {
				                   u16 i = 5;
				                   while i > 0 {
				                     print(i);
				                     i = i - 1;
				                   }
				                   }"""));

		assertEquals(new StmtLoop(new ExprBoolLiteral(true, locS(0, 7)),
		                          List.of(
				                          printStmt(new ExprVarAccess("i", locS(1, 8)),
				                                    locS(1, 2))
		                          ),
		                          List.of(),
		                          locS(0, 0)),
		             parseStatement("""
				                            while (true) {
				                              print(i);
				                            }"""));

		assertEquals(new StmtLoop(new ExprBoolLiteral(true, locS(0, 6)),
		                          List.of(
				                          printStmt(new ExprVarAccess("i", locS(1, 8)),
				                                    locS(1, 2))
		                          ),
		                          List.of(),
		                          locS(0, 0)),
		             parseStatement("""
				                            while true {
				                              print(i);
				                            }"""));

		assertEquals(new StmtLoop(new ExprBinary(ExprBinary.Op.Equals,
		                                         new ExprBinary(ExprBinary.Op.And,
		                                                        new ExprVarAccess("i", locS(0, 7)),
		                                                        new ExprIntLiteral(15, locS(0, 11)),
		                                                        locS(0, 9)),
		                                         new ExprIntLiteral(0, locS(0, 19)),
		                                         locS(0, 16)),
		                          List.of(),
		                          List.of(),
		                          locS(0, 0)),
		             parseStatement("""
				                            while (i & 0xf) == 0 {
				                            }"""));

		testIllegalStatement(Messages.expected("{"), locS(0, 12),
		                     """
				                     while i == 0
				                        || i == 2 {
				                     }""");

		assertEquals(new StmtLoop(new ExprBoolLiteral(true, locS(0, 6)),
		                          List.of(
				                          new StmtBreakContinue(true, loc(2, 2))
		                          ),
		                          List.of(),
		                          locS(0, 0)),
		             parseStatement("""
				                            while true {
				                              break;
				                            }"""));

		assertEquals(new StmtLoop(new ExprBoolLiteral(true, locS(0, 6)),
		                          List.of(
				                          new StmtBreakContinue(true, loc(2, 2))
		                          ),
		                          List.of(),
		                          locS(0, 0)),
		             parseStatement("""
				                            while true {
				                              break
				                            }"""));

		assertEquals(new StmtLoop(new ExprBoolLiteral(true, locS(0, 6)),
		                          List.of(
				                          new StmtBreakContinue(false, loc(2, 2))
		                          ),
		                          List.of(),
		                          locS(0, 0)),
		             parseStatement("""
				                            while true {
				                              continue;
				                            }"""));

		assertEquals(new StmtLoop(new ExprBoolLiteral(true, locS(0, 6)),
		                          List.of(
				                          new StmtBreakContinue(false, loc(2, 2))
		                          ),
		                          List.of(),
		                          locS(0, 0)),
		             parseStatement("""
				                            while true {
				                              continue
				                            }"""));
	}

	@Test
	public void testFor() {
		assertEquals(new StmtCompound(List.of(
				             new StmtVarDeclaration("i16", "i", intLit(0, locS(0, 13)),
				                                    locS(0, 5)),
				             new StmtLoop(new ExprBinary(ExprBinary.Op.Lt,
				                                         new ExprVarAccess("i", locS(0, 16)),
				                                         intLit(10, locS(0, 20)),
				                                         locS(0, 18)),
				                          List.of(
						                          printStmt(new ExprVarAccess("i", locS(1, 8)),
						                                    locS(1, 2))
				                          ),
				                          List.of(
						                          assignStmt(new ExprVarAccess("i", locS(0, 24)),
						                                     new ExprBinary(ExprBinary.Op.Add,
						                                                    new ExprVarAccess("i", locS(0, 28)),
						                                                    intLit(1, locS(0, 32)),
						                                                    locS(0, 30)),
						                                     locS(0, 26))
				                          ),
				                          locS(0, 0))
		             ), locS(0, 0)),
		             parseStatement("""
				                            for (i16 i = 0; i < 10; i = i + 1) {
				                              print(i);
				                            }"""));

		assertEquals(new StmtCompound(List.of(
				             new StmtVarDeclaration("i16", "i", intLit(0, locS(0, 12)),
				                                    locS(0, 4)),
				             new StmtLoop(new ExprBinary(ExprBinary.Op.Lt,
				                                         new ExprVarAccess("i", locS(0, 15)),
				                                         intLit(10, locS(0, 19)),
				                                         locS(0, 17)),
				                          List.of(
						                          printStmt(new ExprVarAccess("i", locS(1, 8)),
						                                    locS(1, 2))
				                          ),
				                          List.of(
						                          assignStmt(new ExprVarAccess("i", locS(0, 23)),
						                                     new ExprBinary(ExprBinary.Op.Add,
						                                                    new ExprVarAccess("i", locS(0, 27)),
						                                                    intLit(1, locS(0, 31)),
						                                                    locS(0, 29)),
						                                     locS(0, 25))
				                          ),
				                          locS(0, 0))
		             ), locS(0, 0)),
		             parseStatement("""
				                            for i16 i = 0; i < 10; i = i + 1 {
				                              print(i);
				                            }"""));

		assertEquals(new StmtCompound(List.of(
				             new StmtVarDeclaration("u8", "i", intLit(1, locS(1, 7)),
				                                    locS(1, 0)),
				             new StmtLoop(new ExprBinary(ExprBinary.Op.Lt, new ExprVarAccess("i", locS(2, 7)), intLit(10, locS(2, 11)), locS(2, 9)),
				                          List.of(
						                          printStmt(new ExprVarAccess("i", locS(3, 8)),
						                                    locS(3, 2))
				                          ),
				                          List.of(
						                          assignStmt(new ExprVarAccess("i", locS(2, 15)),
						                                     new ExprBinary(ExprBinary.Op.Add,
						                                                    new ExprVarAccess("i", locS(2, 19)),
						                                                    intLit(1, locS(2, 23)),
						                                                    locS(2, 21)),
						                                     locS(2, 17))
				                          ),
				                          locS(2, 0)
				             )
		             ), locS(0, 0)),
		             parseStatement("""
				                            {
				                            u8 i = 1;
				                            for (; i < 10; i = i + 1) {
				                              print(i);
				                            }
				                            }"""));

		assertEquals(new StmtCompound(List.of(
				             new StmtVarDeclaration("u8", "i", intLit(1, locS(1, 7)),
				                                    locS(1, 0)),
				             new StmtLoop(new ExprBinary(ExprBinary.Op.Lt, new ExprVarAccess("i", locS(2, 6)), intLit(10, locS(2, 10)), locS(2, 8)),
				                          List.of(
						                          printStmt(new ExprVarAccess("i", locS(3, 8)),
						                                    locS(3, 2))
				                          ),
				                          List.of(
						                          assignStmt(new ExprVarAccess("i", locS(2, 14)),
						                                     new ExprBinary(ExprBinary.Op.Add,
						                                                    new ExprVarAccess("i", locS(2, 18)),
						                                                    intLit(1, locS(2, 22)),
						                                                    locS(2, 20)),
						                                     locS(2, 16))
				                          ),
				                          locS(2, 0)
				             )
		             ), locS(0, 0)),
		             parseStatement("""
				                            {
				                            u8 i = 1;
				                            for ; i < 10; i = i + 1 {
				                              print(i);
				                            }
				                            }"""));

		assertEquals(new StmtCompound(List.of(
				             new StmtVarDeclaration("u8", "i", intLit(5, locS(1, 7)),
				                                    locS(1, 0)),
				             new StmtLoop(new ExprBinary(ExprBinary.Op.Gt,
				                                         new ExprVarAccess("i", locS(2, 6)),
				                                         intLit(0, locS(2, 10)),
				                                         locS(2, 8)),
				                          List.of(
						                          printStmt(new ExprVarAccess("i", locS(3, 8)),
						                                    locS(3, 2)),
						                          assignStmt(new ExprVarAccess("i", locS(4, 2)),
						                                     new ExprBinary(ExprBinary.Op.Sub,
						                                                    new ExprVarAccess("i", locS(4, 6)),
						                                                    intLit(1, locS(4, 10)),
						                                                    locS(4, 8)),
						                                     locS(4, 4))
				                          ),
				                          List.of(),
				                          locS(2, 0))
		             ), locS(0, 0)),
		             parseStatement("""
				                            {
				                            u8 i = 5;
				                            for (;i > 0;) {
				                              print(i);
				                              i = i - 1;
				                            }
				                            }"""));

		assertEquals(new StmtCompound(List.of(
				             new StmtVarDeclaration("u8", "i", intLit(5, locS(1, 7)),
				                                    locS(1, 0)),
				             new StmtLoop(new ExprBinary(ExprBinary.Op.Gt,
				                                         new ExprVarAccess("i", locS(2, 5)),
				                                         intLit(0, locS(2, 9)),
				                                         locS(2, 7)),
				                          List.of(
						                          printStmt(new ExprVarAccess("i", locS(3, 8)),
						                                    locS(3, 2)),
						                          assignStmt(new ExprVarAccess("i", locS(4, 2)),
						                                     new ExprBinary(ExprBinary.Op.Sub,
						                                                    new ExprVarAccess("i", locS(4, 6)),
						                                                    intLit(1, locS(4, 10)),
						                                                    locS(4, 8)),
						                                     locS(4, 4))
				                          ),
				                          List.of(),
				                          locS(2, 0))
		             ), locS(0, 0)),
		             parseStatement("""
				                            {
				                            u8 i = 5;
				                            for ;i > 0; {
				                              print(i);
				                              i = i - 1;
				                            }
				                            }"""));

		assertEquals(new StmtCompound(List.of(
				             new StmtVarDeclaration("u8", "i", intLit(5, locS(1, 7)),
				                                    locS(1, 0)),
				             new StmtLoop(new ExprBoolLiteral(true, locS(2, 0)),
				                          List.of(
						                          printStmt(new ExprVarAccess("i", locS(3, 8)),
						                                    locS(3, 2)),
						                          assignStmt(new ExprVarAccess("i", locS(4, 2)),
						                                     new ExprBinary(ExprBinary.Op.Sub,
						                                                    new ExprVarAccess("i", locS(4, 6)),
						                                                    intLit(1, locS(4, 10)),
						                                                    locS(4, 8)),
						                                     locS(4, 4))
				                          ),
				                          List.of(),
				                          locS(2, 0))
		             ), locS(0, 0)),
		             parseStatement("""
				                            {
				                            u8 i = 5;
				                            for (;;) {
				                              print(i);
				                              i = i - 1;
				                            }
				                            }"""));

		assertEquals(new StmtCompound(List.of(
				             new StmtVarDeclaration("u8", "i", intLit(5, locS(1, 7)),
				                                    locS(1, 0)),
				             new StmtLoop(new ExprBoolLiteral(true, locS(2, 0)),
				                          List.of(
						                          printStmt(new ExprVarAccess("i", locS(3, 8)),
						                                    locS(3, 2)),
						                          assignStmt(new ExprVarAccess("i", locS(4, 2)),
						                                     new ExprBinary(ExprBinary.Op.Sub,
						                                                    new ExprVarAccess("i", locS(4, 6)),
						                                                    intLit(1, locS(4, 10)),
						                                                    locS(4, 8)),
						                                     locS(4, 4))
				                          ),
				                          List.of(),
				                          locS(2, 0))
		             ), locS(0, 0)),
		             parseStatement("""
				                            {
				                            u8 i = 5;
				                            for ;; {
				                              print(i);
				                              i = i - 1;
				                            }
				                            }"""));
	}

	@Test
	public void testFunctions() {
		Assert.assertEquals(new Program(List.of(), List.of(),
		                                List.of(
				                                Function.createInstance("main", "void", List.of(),
				                                                        List.of(
						                                                        new StmtVarDeclaration("u8", "i", intLit(10, loc(1, 11)),
						                                                                               loc(1, 4)),
						                                                        printStmt(new ExprVarAccess("i", loc(2, 10)),
						                                                                  loc(2, 4))
				                                                        ),
				                                                        loc(0, 0)),
				                                Function.createInstance("fooBar", "void", List.of(new Function.Parameter("u8", "a", loc(4, 12))),
				                                                        List.of(),
				                                                        loc(4, 0))
		                                ),
		                                List.of(),
		                                List.of()
		                    ),
		                    parseProgram("""
				                                 void main() {
				                                     u8 i = 10;
				                                     print(i);
				                                 }
				                                 void fooBar(u8 a) {
				                                 }"""));

		assertEquals(new Program(List.of(), List.of(),
		                         List.of(
				                         Function.createInstance("main", "void", List.of(),
				                                                 List.of(
						                                                 new StmtVarDeclaration("u8", "i",
						                                                                        new ExprFuncCall("one", List.of(), loc(1, 11)),
						                                                                        loc(1, 4)),
						                                                 new StmtIf(new ExprBinary(ExprBinary.Op.Equals,
						                                                                           new ExprVarAccess("i", loc(2, 8)),
						                                                                           intLit(0, loc(2, 13)),
						                                                                           loc(2, 10)),
						                                                            List.of(
								                                                            new StmtReturn(null, loc(3, 8))
						                                                            ),
						                                                            List.of(),
						                                                            loc(2, 4)),
						                                                 printStmt(new ExprVarAccess("i", loc(5, 10)),
						                                                           loc(5, 4))
				                                                 ),
				                                                 loc(0, 0)),
				                         Function.createInstance("one", "u8", List.of(),
				                                                 List.of(
						                                                 new StmtReturn(intLit(1, loc(8, 10)),
						                                                                loc(8, 3))
				                                                 ),
				                                                 loc(7, 0))
		                         ),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram("""
				                          void main() {
				                              u8 i = one();
				                              if (i == 0) {
				                                  return;
				                              }
				                              print(i);
				                          }
				                          u8 one() {
				                             return 1;
				                          }"""));
	}

	@Test
	public void testGlobal() {
		assertEquals(new Program(List.of(),
		                         List.of(
				                         new StmtVarDeclaration("i16", "space",
				                                                new ExprIntLiteral(32, loc(0, 12)),
				                                                loc(0, 0))
		                         ),
		                         List.of(),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram("""
				                          i16 space = 0x20;"""));

		assertEquals(new Program(List.of(),
		                         List.of(
				                         new StmtVarDeclaration("i16", "space",
				                                                new ExprIntLiteral(32, loc(0, 12)),
				                                                loc(0, 0))
		                         ),
		                         List.of(),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram("""
				                          i16 space = 0x20"""));
	}

	@Test
	public void testArrays() {
		assertEquals(new Program(List.of(), List.of(
				             new StmtArrayDeclaration("u8", "str", 4,
				                                      loc(0, 0))
		             ), List.of(), List.of(), List.of()),
		             parseProgram("u8 str[4];"));

		assertEquals(new Program(List.of(), List.of(
				             new StmtArrayDeclaration("u8", "str", 4,
				                                      loc(0, 0))
		             ), List.of(), List.of(), List.of()),
		             parseProgram("u8 str[4]"));

		assertEquals(new StmtArrayDeclaration("u8", "buffer", 256,
		                                      locS(0, 0)),
		             parseStatement("u8 buffer[256];"));

		assertEquals(new StmtArrayDeclaration("u8", "buffer", 256,
		                                      locS(0, 0)),
		             parseStatement("u8 buffer[256]"));

		assertEquals(assignStmt(new ExprArrayAccess(new ExprVarAccess("buffer", locS(0, 0)),
		                                            new ExprVarAccess("i", locS(0, 7))),
		                        new ExprArrayAccess(new ExprVarAccess("buffer", locS(0, 12)),
		                                            new ExprBinary(ExprBinary.Op.Add,
		                                                           new ExprVarAccess("i", locS(0, 19)),
		                                                           intLit(1, locS(0, 23)),
		                                                           locS(0, 21))),
		                        locS(0, 10)),
		             parseStatement("buffer[i] = buffer[i + 1];"));

		assertEquals(assignStmt(new ExprArrayAccess(new ExprVarAccess("buffer", locS(0, 0)),
		                                            new ExprVarAccess("i", locS(0, 7))),
		                        new ExprArrayAccess(new ExprVarAccess("buffer", locS(0, 12)),
		                                            new ExprBinary(ExprBinary.Op.Add,
		                                                           new ExprVarAccess("i", locS(0, 19)),
		                                                           intLit(1, locS(0, 23)),
		                                                           locS(0, 21))),
		                        locS(0, 10)),
		             parseStatement("buffer[i] = buffer[i + 1]"));

		testIllegal(Messages.expectedIntegerConstant(), loc(1, 9),
		            """
				            const a = 0;
				            u8 array[a];""");

		testIllegal(Messages.expectedIntegerConstant(), loc(1, 9),
		            """
				            const a = 0;
				            u8 array[a]""");
	}

	@Test
	public void testUnaryOperators() {
		assertEquals(assignStmt(new ExprVarAccess("a", locS(0, 0)),
		                        new ExprUnary(ExprUnary.Op.Neg,
		                                      new ExprVarAccess("a", locS(0, 5)),
		                                      locS(0, 4)),
		                        locS(0, 2)),
		             parseStatement("a = -a;"));

		assertEquals(assignStmt(new ExprVarAccess("a", locS(0, 0)),
		                        new ExprUnary(ExprUnary.Op.Com,
		                                      new ExprVarAccess("a", locS(0, 5)),
		                                      locS(0, 4)),
		                        locS(0, 2)),
		             parseStatement("a = ~a;"));

		assertEquals(assignStmt(new ExprVarAccess("a", locS(0, 0)),
		                        new ExprUnary(ExprUnary.Op.NotLog,
		                                      new ExprVarAccess("a", locS(0, 5)),
		                                      locS(0, 4)),
		                        locS(0, 2)),
		             parseStatement("a = !a;"));

		assertEquals(assignStmt(new ExprVarAccess("a", locS(0, 0)),
		                        new ExprUnary(ExprUnary.Op.NotLog,
		                                      new ExprVarAccess("a", locS(0, 5)),
		                                      locS(0, 4)),
		                        locS(0, 2)),
		             parseStatement("a = !a"));
	}

	@Test
	public void testCast() {
		assertEquals(assignStmt(new ExprVarAccess("c", locS(0, 0)),
		                        new ExprBinary(ExprBinary.Op.Sub,
		                                       new ExprVarAccess("a", locS(0, 5)),
		                                       new ExprVarAccess("b", locS(0, 10)),
		                                       locS(0, 8)),
		                        locS(0, 2)),
		             parseStatement("c = (a) - b"));
		assertEquals(assignStmt(new ExprVarAccess("result", locS(0, 0)),
		                        new ExprBinary(ExprBinary.Op.Multiply,
		                                       ExprCast.cast("u8",
		                                                     new ExprVarAccess("ptr", locS(0, 9)),
		                                                     locS(0, 16)),
		                                       intLit(2, locS(0, 19)),
		                                       locS(0, 18)),
		                        locS(0, 7)),
		             parseStatement("result = ptr as u8*2"));
		assertEquals(assignStmt(new ExprVarAccess("result", locS(0, 0)),
		                        ExprCast.cast("u8*",
		                                      new ExprVarAccess("ptr", locS(0, 9)),
		                                      locS(0, 17)),
		                        locS(0, 7)),
		             parseStatement("result = ptr as (u8*)"));
		assertEquals(new StmtVarDeclaration("u8", "chosen",
		                                    ExprCast.cast("u8",
		                                                  new ExprBinary(ExprBinary.Op.Mod,
		                                                                 new ExprFuncCall("random16", List.of(), locS(0, 13)),
		                                                                 ExprCast.cast("i16",
		                                                                               new ExprVarAccess("emptyCount", locS(0, 26)),
		                                                                               locS(0, 40)),
		                                                                 locS(0, 24)),
		                                                  locS(0, 48)),
		                                    locS(0, 0)),
		             parseStatement("u8 chosen = (random16() % emptyCount as i16) as u8;"));
	}

	@Test
	public void testGroupedIdentifierBeforeBinaryOperator() {
		for (Map.Entry<ExprBinary.Op, String> entry : Map.of(ExprBinary.Op.Sub, "-",
		                                                     ExprBinary.Op.Multiply, "*",
		                                                     ExprBinary.Op.And, "&").entrySet()) {
			assertEquals(assignStmt(new ExprVarAccess("result", locS(0, 0)),
			                        new ExprBinary(entry.getKey(), new ExprVarAccess("a", locS(0, 10)),
			                                       new ExprVarAccess("b", locS(0, 15)), locS(0, 13)),
			                        locS(0, 7)),
			             parseStatement("result = (a) " + entry.getValue() + " b;"));
		}
	}

	@Test
	public void testStruct() {
		assertEquals(new Program(List.of(
				             new TypeDef("Foo", null, List.of(
						             new TypeDef.Part("x", "u8", null, loc(0, 20)),
						             new TypeDef.Part("y", "u8", null, loc(0, 26))
				             ), loc(0, 0))
		             ), List.of(),
		                         List.of(
				                         Function.createInstance("bla", "void", List.of(),
				                                                 List.of(
						                                                 new StmtArrayDeclaration("Foo", "foos", 10, loc(3, 2)),
						                                                 assignStmt(new ExprMemberAccess(new ExprArrayAccess(new ExprVarAccess("foos", loc(4, 2)),
						                                                                                                     intLit(0, loc(4, 7))),
						                                                                                 "x",
						                                                                                 null,
						                                                                                 loc(4, 10)),
						                                                            intLit(1, loc(4, 14)),
						                                                            loc(4, 12))
				                                                 ),
				                                                 loc(2, 0)
				                         )
		                         ),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram("""
				                          typedef Foo struct (u8 x, u8 y);

				                          void bla() {
				                            Foo foos[10];
				                            foos[0].x = 1;
				                          }"""));

		assertEquals(new Program(List.of(
				             new TypeDef("Foo", null, List.of(
						             new TypeDef.Part("x", "u8", null, loc(0, 20)),
						             new TypeDef.Part("y", "u8", null, loc(0, 26))
				             ), loc(0, 0))
		             ), List.of(),
		                         List.of(
				                         Function.createInstance("bla", "void", List.of(),
				                                                 List.of(
						                                                 new StmtArrayDeclaration("Foo", "foos", 10, loc(3, 2)),
						                                                 assignStmt(new ExprMemberAccess(new ExprArrayAccess(new ExprVarAccess("foos", loc(4, 2)),
						                                                                                                     intLit(0, loc(4, 7))),
						                                                                                 "x",
						                                                                                 null,
						                                                                                 loc(4, 10)),
						                                                            intLit(1, loc(4, 14)),
						                                                            loc(4, 12))
				                                                 ),
				                                                 loc(2, 0)
				                         )
		                         ),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram("""
				                          typedef Foo struct (u8 x, u8 y)

				                          void bla() {
				                            Foo foos[10]
				                            foos[0].x = 1
				                          }"""));
	}

	@Test
	public void testAsm() {
		assertEquals(new Program(List.of(), List.of(),
		                         List.of(
				                         Function.createAsmInstance("zero", "i64", List.of(), List.of(
						                                                    "mov rax, 0"
				                                                    ),
				                                                    loc(0, 0)
				                         )
		                         ),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram("""
				                          i64 zero() asm {
				                            "mov rax, 0"
				                          }"""));
	}

	@Test
	public void testConst() {
		assertEquals(new Program(List.of(), List.of(),
		                         List.of(
				                         Function.createInstance("zero", "i64", List.of(), List.of(
						                                                 new StmtReturn(intLit(0, loc(3, 9)),
						                                                                loc(3, 2)
						                                                 )
				                                                 ),
				                                                 loc(2, 0)
				                         )
		                         ),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram("""
				                          const TEN = 10;
				                          const ZERO = TEN - 5 * 2;
				                          i64 zero() {
				                            return ZERO;
				                          }"""));

		assertEquals(new Program(List.of(), List.of(),
		                         List.of(
				                         Function.createInstance("zero", "i64", List.of(), List.of(
						                                                 new StmtReturn(intLit(0, loc(3, 9)),
						                                                                loc(3, 2)
						                                                 )
				                                                 ),
				                                                 loc(2, 0)
				                         )
		                         ),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram("""
				                          const TEN = 10
				                          const ZERO = TEN - 5 * 2
				                          i64 zero() {
				                            return ZERO
				                          }"""));

		assertEquals(new Program(List.of(),
		                         List.of(
				                         new StmtArrayDeclaration("u8", "a", 0, null, null, 10, loc(1, 0))
		                         ),
		                         List.of(
				                         new Function("foo", "void", null, List.of(),
				                                      List.of(),
				                                      List.of(
						                                      new StmtArrayDeclaration("u8", "b", 0, null, null, 11, loc(3, 2))
				                                      ),
				                                      List.of(), loc(2, 0))
		                         ),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram("""
				                          const TEN = 10;
				                          u8 a[TEN];
				                          void foo() {
				                            u8 b[TEN + 1];
				                          }"""));

		testIllegal(Messages.unknownConstant("BAR"), loc(0, 12),
		            "const FOO = BAR + 1;");

		testIllegal(Messages.divisionByZero(), loc(0, 17),
		            "const FOO = 10 / 0");

		testIllegal(Messages.divisionByZero(), loc(0, 17),
		            "const FOO = 10 % 0");

		testIllegal(Messages.constantAlreadyDefinedAt("FOO", loc(0, 12)), loc(1, 6),
		            """
				            const FOO = 1;
				            const FOO = 2;""");

		testIllegal(Messages.expressionNotSupportedInConstant(), loc(0, 12),
		            "const FOO = max(1, 2);");
	}

	@Test
	public void testTypedLiterals() {
		assertEquals(new StmtVarDeclaration("u8", "foo", new ExprIntLiteral(1, locS(0, 9)),
		                                    locS(0, 0)),
		             parseStatement("u8 foo = 1;"));
		assertEquals(new StmtVarDeclaration("u8", "foo", new ExprIntLiteral(1, Type.I16, locS(0, 9)),
		                                    locS(0, 0)),
		             parseStatement("u8 foo = 1i16;"));
		testIllegal(Messages.integerLiteralDoesNotFit(256, Type.U8), loc(0, 9),
		            "u8 foo = 256u8");
		testIllegal(Messages.integerLiteralDoesNotFit(32768, Type.I16), loc(0, 10),
		            "i16 foo = 32768i16");
	}

	@Test
	public void testNegativeLiteralFolding() {
		assertEquals(new StmtVarDeclaration("i16", "foo",
		                                    new ExprIntLiteral(-2, locS(0, 10)),
		                                    locS(0, 0)),
		             parseStatement("i16 foo = - 2"));
		assertEquals(new StmtVarDeclaration("i8", "foo",
		                                    new ExprIntLiteral(-128, Type.I8, locS(0, 9)),
		                                    locS(0, 0)),
		             parseStatement("i8 foo = -128i8"));
		assertEquals(new StmtVarDeclaration("i16", "foo",
		                                    new ExprIntLiteral(-1, Type.I16, locS(0, 10)),
		                                    locS(0, 0)),
		             parseStatement("i16 foo = -1i16"));
		assertEquals(new StmtVarDeclaration("i16", "foo",
		                                    new ExprIntLiteral(-32768, Type.I16, locS(0, 10)),
		                                    locS(0, 0)),
		             parseStatement("i16 foo = -32768i16"));
		assertEquals(new StmtVarDeclaration("i16", "foo",
		                                    new ExprBinary(ExprBinary.Op.Sub,
		                                                   new ExprIntLiteral(1, locS(0, 10)),
		                                                   new ExprIntLiteral(2, locS(0, 12)),
		                                                   locS(0, 11)),
		                                    locS(0, 0)),
		             parseStatement("i16 foo = 1-2"));
		testIllegal(Messages.integerLiteralDoesNotFit(-32769, Type.I16), loc(0, 10),
		            "i16 foo = -32769i16");
		testIllegal(Messages.integerLiteralDoesNotFit(-1, Type.U8), loc(0, 9),
		            "u8 foo = -1u8");
	}

	@Test
	public void testTypedLiteralUpperBounds() {
		assertEquals(new StmtVarDeclaration("u8", "foo",
		                                    new ExprIntLiteral(255, Type.U8, locS(0, 9)),
		                                    locS(0, 0)),
		             parseStatement("u8 foo = 255u8;"));
		assertEquals(new StmtVarDeclaration("i16", "foo",
		                                    new ExprIntLiteral(32767, Type.I16, locS(0, 10)),
		                                    locS(0, 0)),
		             parseStatement("i16 foo = 32767i16;"));
	}

	@Test
	public void testFailures() {
		testIllegal(Messages.expectedRootElement(), loc(0, 0),
		            "&");

		testIllegal(Messages.expectedLValue(), loc(1, 4),
		            """
				            void main() {
				                10
				            }""");

		// different check:
		testIllegal(Messages.expectedStatementOrClosingBrace(), loc(1, 4),
		            """
				            void main() {
				                ,
				            }""");
	}

	@Test
	public void testIfDef() {
		final String input = """
				#ifdef X86_64
				void print(i64 a) {
				}
				#endif
				#ifdef Z8
				void print(i16 a) {
				}
				#endif
				""";
		assertEquals(new Program(List.of(),
		                         List.of(),
		                         List.of(
				                         new Function("print", "void", null, List.of(new Function.Parameter("i64", "a", loc(1, 11))),
				                                      List.of(),
				                                      List.of(),
				                                      List.of(), loc(1, 0))
		                         ),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram(input, Set.of("X86_64")));
		assertEquals(new Program(List.of(),
		                         List.of(),
		                         List.of(
				                         new Function("print", "void", null, List.of(new Function.Parameter("i16", "a", loc(5, 11))),
				                                      List.of(),
				                                      List.of(),
				                                      List.of(), loc(5, 0))
		                         ),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram(input, Set.of("Z8")));

		testIllegal("Expected IDENTIFIER but got LINEBREAK", loc(0, 6),
		            """
				            #ifdef
				            void main() {
				            }""");
		testIllegal(Messages.unclosedIfdef(), loc(0, 0),
		            """
				            #ifdef X86_64
				            void main() {
				            }""");
		testIllegal(Messages.unclosedIfdef(), loc(0, 0),
		            """
				            #ifdef X86_64
				            void main() {
				            }""", Set.of("X86_64"));
		testIllegal(Messages.endifWithoutIfdef(), loc(2, 0),
		            """
				            void main() {
				            }
				            #endif
				            """);
	}

	@Test
	public void testIfDef2() {
		final String input = """
				#ifdef X86_64
				      #ifdef __WINDOWS
				        void print(i64 a) {}
				      #endif
				      #ifdef __LINUX
				        void print(i16 a) {}
				      #endif
				#endif
				""";
		assertEquals(new Program(List.of(),
		                         List.of(),
		                         List.of(
				                         new Function("print", "void", null, List.of(new Function.Parameter("i64", "a", loc(2, 19))),
				                                      List.of(),
				                                      List.of(),
				                                      List.of(), loc(2, 8))
		                         ),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram(input, Set.of("X86_64", "__WINDOWS")));
		assertEquals(new Program(List.of(),
		                         List.of(),
		                         List.of(
				                         new Function("print", "void", null, List.of(new Function.Parameter("i16", "a", loc(5, 19))),
				                                      List.of(),
				                                      List.of(),
				                                      List.of(), loc(5, 8))
		                         ),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram(input, Set.of("X86_64", "__LINUX")));
		assertEquals(new Program(List.of(),
		                         List.of(),
		                         List.of(),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram(input, Set.of("Z8")));
	}

	@Test
	public void testIfDef3() {
		final String input = """
				#ifdef A
				  #ifdef B
				    u8 a = 0
				  #else
				    u8 a = 1
				  #endif
				#else
				  #ifdef B
				    u8 a = 2
				  #else
				    u8 a = 3
				  #endif
				#endif
				""";
		assertEquals(new Program(List.of(),
		                         List.of(
				                         new StmtVarDeclaration("u8", "a",
				                                                new ExprIntLiteral(3, loc(10, 11)),
				                                                loc(10, 4))
		                         ),
		                         List.of(),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram(input, Set.of()));
		assertEquals(new Program(List.of(),
		                         List.of(
				                         new StmtVarDeclaration("u8", "a",
				                                                new ExprIntLiteral(1, loc(4, 11)),
				                                                loc(4, 4))
		                         ),
		                         List.of(),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram(input, Set.of("A")));
		assertEquals(new Program(List.of(),
		                         List.of(
				                         new StmtVarDeclaration("u8", "a",
				                                                new ExprIntLiteral(0, loc(2, 11)),
				                                                loc(2, 4))
		                         ),
		                         List.of(),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram(input, Set.of("A", "B")));
		assertEquals(new Program(List.of(),
		                         List.of(
				                         new StmtVarDeclaration("u8", "a",
				                                                new ExprIntLiteral(2, loc(8, 11)),
				                                                loc(8, 4))
		                         ),
		                         List.of(),
		                         List.of(),
		                         List.of()
		             ),
		             parseProgram(input, Set.of("B")));
	}

	@Test
	public void testReturn() {
		final Program program = Parser.parse("""
				                                     const compact = true

				                                     void showCursor(u8 row, u8 column, bool show) {
				                                       if compact {
				                                         if show {
				                                           i16 x = columnToX(column)
				                                           setCursor(row, x)
				                                         }
				                                         return
				                                       }

				                                       i16 x = columnToX(column)
				                                       setCursor(row, x - 1)
				                                     }""", Set.of());
		assertEquals(new Program(List.of(), List.of(),
		                         List.of(
				                         new Function("showCursor", "void", null, List.of(
						                         new Function.Parameter("u8", "row", loc(2, 16)),
						                         new Function.Parameter("u8", "column", loc(2, 24)),
						                         new Function.Parameter("bool", "show", loc(2, 35))
				                         ), List.of(), List.of(
						                         new StmtIf(new ExprBoolLiteral(true, loc(3, 5)),
						                                    List.of(
								                                    new StmtIf(new ExprVarAccess("show", loc(4, 7)), List.of(
										                                    new StmtVarDeclaration("i16", "x",
										                                                           new ExprFuncCall("columnToX", List.of(
												                                                           new ExprVarAccess("column", loc(5, 24))
										                                                           ), loc(5, 14)),
										                                                           loc(5, 6)),
										                                    new StmtExpr(new ExprFuncCall("setCursor",
										                                                                  List.of(
												                                                                  new ExprVarAccess("row", loc(6, 16)),
												                                                                  new ExprVarAccess("x", loc(6, 21))
										                                                                  ), loc(6, 6)))
								                                    ), List.of(), loc(4, 4)),
								                                    new StmtReturn(null, loc(8, 4))
						                                    ),
						                                    List.of(), loc(3, 2)),
						                         new StmtVarDeclaration("i16", "x",
						                                                new ExprFuncCall("columnToX",
						                                                                 List.of(
								                                                                 new ExprVarAccess("column", loc(11, 20))
						                                                                 ),
						                                                                 loc(11, 10)),
						                                                loc(11, 2)),
						                         new StmtExpr(new ExprFuncCall("setCursor",
						                                                       List.of(
								                                                       new ExprVarAccess("row", loc(12, 12)),
								                                                       new ExprBinary(ExprBinary.Op.Sub,
								                                                                      new ExprVarAccess("x", loc(12, 17)),
								                                                                      intLit(1, loc(12, 21)),
								                                                                      loc(12, 19))
						                         ), loc(12, 2)))
				                         ), List.of(), loc(2, 0))
		                         ),
		                         List.of(),
		                         List.of()
		), program);
	}

	@Test
	public void testStatementsFollowReturn() {
		final Program program = Parser.parse(SNIPPET_STATEMENTS_FOLLOW_RETURN, Set.of());
		assertEquals(new Program(List.of(), List.of(), List.of(
				new Function("f1", "void", null, List.of(), List.of(), List.of(
						new StmtVarDeclaration("i16", "a", new ExprIntLiteral(1, loc(1, 10)), loc(1, 2)),
						new StmtReturn(null, loc(2, 2)),
						assignStmt(new ExprVarAccess("a", loc(3, 2)),
						           new ExprIntLiteral(2, loc(3, 6)),
						           loc(3, 4))
				), List.of(), loc(0, 0)),
				new Function("f2", "void", null, List.of(), List.of(), List.of(
						new StmtVarDeclaration("i16", "a", new ExprIntLiteral(1, loc(6, 10)), loc(6, 2)),
						new StmtCompound(List.of(
								new StmtReturn(null, loc(8, 4)),
								assignStmt(new ExprVarAccess("a", loc(9, 4)),
								           new ExprIntLiteral(2, loc(9, 8)),
								           loc(9, 6))
						), loc(7, 2)),
						assignStmt(new ExprVarAccess("a", loc(11, 2)),
						           new ExprIntLiteral(3, loc(11, 6)),
						           loc(11, 4))
				), List.of(), loc(5, 0))
		), List.of(), List.of()), program);
	}

	private static void testIllegalStatement(String expectedMessage, Location expectedLocation, String text) {
		testIllegal(expectedMessage, expectedLocation, getStatementTestingMiniProgram(text));
	}

	private static void testIllegal(String expectedMessage, Location expectedLocation, String input) {
		testIllegal(expectedMessage, expectedLocation, input, Set.of());
	}

	private static void testIllegal(String expectedMessage, Location expectedLocation, String input, Set<String> defines) {
		try {
			parseProgram(input, defines);
			Assert.fail();
		}
		catch (SyntaxException ex) {
			Assert.assertEquals(expectedMessage, ex.getMessage());
			Assert.assertEquals(expectedLocation, ex.location);
		}
	}

	@NotNull
	private static Program parseProgram(String text) {
		return parseProgram(text, Set.of());
	}

	@NotNull
	private static Program parseProgram(String text, Set<String> defines) {
		return Parser.parse(text, defines);
	}

	@NotNull
	private static Statement parseStatement(String text) {
		final Program program = parseProgram(getStatementTestingMiniProgram(text));
		return program.functions().getFirst().statements().getFirst();
	}

	@NotNull
	private static String getStatementTestingMiniProgram(String text) {
		return "void main() {\n" + text + "\n}";
	}

	@NotNull
	private static Location locS(int line, int column) {
		return new Location(line + 1, column);
	}

	@NotNull
	private static StmtAssign assignStmt(Expression left, Expression right, Location loc) {
		return new StmtAssign(left, right, loc);
	}

	private static Statement printStmt(Expression expression, Location loc) {
		return new StmtExpr(new ExprFuncCall("print", List.of(expression), loc));
	}

	private static ExprIntLiteral intLit(int value, Location location) {
		return new ExprIntLiteral(value, null, location);
	}

	private static void assertEquals(@NotNull Function expectedFunction, @NotNull Function currentFunction) {
		Assert.assertEquals(expectedFunction.name(), currentFunction.name());
		Assert.assertEquals(expectedFunction.typeString(), currentFunction.typeString());
		Assert.assertEquals(expectedFunction.returnType(), currentFunction.returnType());
		Assert.assertEquals(expectedFunction.parameters(), currentFunction.parameters());
		Assert.assertEquals(expectedFunction.localVars(), currentFunction.localVars());
		Assert.assertEquals(expectedFunction.location(), currentFunction.location());
		assertEquals(expectedFunction.statements(), currentFunction.statements());
		Assert.assertEquals(expectedFunction.asmLines(), currentFunction.asmLines());
		Assert.assertEquals(expectedFunction, currentFunction);
	}

	private static void assertEquals(List<Statement> expectedStatements, List<Statement> currentStatements) {
		TestUtils.assertEquals(expectedStatements, currentStatements,
		                       ParserTest::assertEquals);
	}

	private static void assertEquals(@Nullable Statement expectedStatement, @Nullable Statement currentStatement) {
		if (expectedStatement == null) {
			Assert.assertNull(currentStatement);
			return;
		}

		Assert.assertNotNull(currentStatement);
		if (expectedStatement instanceof StmtCompound expC
		    && currentStatement instanceof StmtCompound currC) {
			assertEquals(expC.statements(), currC.statements());
		}
		else if (expectedStatement instanceof StmtIf expIf
		         && currentStatement instanceof StmtIf currIf) {
			assertEquals(expIf.condition(), currIf.condition());
			assertEquals(expIf.thenStatements(), currIf.thenStatements());
			assertEquals(expIf.elseStatements(), currIf.elseStatements());
		}
		else if (expectedStatement instanceof StmtLoop expLoop
		         && currentStatement instanceof StmtLoop currLoop) {
			assertEquals(expLoop.condition(), currLoop.condition());
			assertEquals(expLoop.bodyStatements(), currLoop.bodyStatements());
			assertEquals(expLoop.iteration(), currLoop.iteration());
		}
		else if (expectedStatement instanceof StmtExpr expExpr
		         && currentStatement instanceof StmtExpr currExpr) {
			assertEquals(expExpr.expression(), currExpr.expression());
		}
		else if (expectedStatement instanceof StmtVarDeclaration expDecl
		         && currentStatement instanceof StmtVarDeclaration currDecl) {
			assertEquals(expDecl.expression(), currDecl.expression());
		}
		Assert.assertEquals(expectedStatement, currentStatement);
	}

	private static void assertEquals(@Nullable Expression expectedNode, @Nullable Expression currentNode) {
		if (expectedNode == null) {
			Assert.assertNull(currentNode);
			return;
		}

		Assert.assertNotNull(currentNode);
		if (expectedNode instanceof ExprBinary exprBinary
		    && currentNode instanceof ExprBinary currBinary) {
			assertEquals(exprBinary.left(), currBinary.left());
			assertEquals(exprBinary.right(), currBinary.right());
		}
		else if (expectedNode instanceof ExprUnary expDeref
		         && currentNode instanceof ExprUnary currDeref) {
			assertEquals(expDeref.expression(), currDeref.expression());
		}
		else if (expectedNode instanceof ExprArrayAccess exprArray
		         && currentNode instanceof ExprArrayAccess currArray) {
			assertEquals(exprArray.index(), currArray.index());
		}
		Assert.assertEquals(expectedNode.getClass(), currentNode.getClass());
		Assert.assertEquals(expectedNode.location(), currentNode.location());
		Assert.assertEquals(expectedNode, currentNode);
	}
}
