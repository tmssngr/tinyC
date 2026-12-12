package com.regnis.tinyc;

import com.regnis.tinyc.ast.*;

import java.util.*;

import org.jetbrains.annotations.*;

/**
 * @author Thomas Singer
 */
public class Messages {
	@NotNull
	public static String expectedLValue() {
		return "Expected expression to be an l-value";
	}

	@NotNull
	public static String operationNotSupportedForTypes(ExprBinary.Op op, Type leftType, Type rightType) {
		return "Operation " + op + " is not supported for " + leftType + " and " + rightType;
	}

	@NotNull
	public static String cantCastFromTo(Type type1, Type type2) {
		return "Can't cast from " + type1 + " to " + type2;
	}

	@NotNull
	public static String needExplicitCast(Type type1, Type type2) {
		return "Got " + type1 + " but expected " + type2 + " - need explicit cast (" + type2 + ")";
	}

	@NotNull
	public static String integerLiteralDoesNotFit(int value, Type type) {
		return "The number literal " + value + " does not fit into type " + type + " which covers values between " + type.min() + " and " + type.max();
	}

	@NotNull
	public static String functionAlreadDeclaredAt(String name, Location location) {
		return "Function '" + name + "' has already been declared at " + location;
	}

	@NotNull
	public static String functionMustReturnType(@Nullable Type expectedReturnType) {
		return "The function must return type " + expectedReturnType;
	}

	@NotNull
	public static String undeclaredVariable(String varName) {
		return "Undeclared variable '" + varName + "'";
	}

	@NotNull
	public static String returnExpectedExpressionOfType(Type expectedReturnType) {
		return "Expected expression of type '" + expectedReturnType + "'";
	}

	@NotNull
	public static String cantReturnAnythingFromVoidFunction() {
		return "Can't return anything from a void function";
	}

	@NotNull
	public static String undeclaredFunction(String name, List<Type> argTypes, List<List<Type>> alternatives) {
		final StringBuilder buffer = new StringBuilder();
		buffer.append("Undeclared function ");
		functionWithType(name, argTypes, buffer);
		if (alternatives.size() > 0) {
			buffer.append(" but found ");
			for (List<Type> alternative : alternatives) {
				buffer.append("\n  ");
				functionWithType(name, alternative, buffer);
			}
		}
		return buffer.toString();
	}

	@NotNull
	public static String variableAlreadyDeclaredAt(String varName, Location location) {
		return "Variable '" + varName + "' has already been declared at " + location;
	}

	@NotNull
	public static String unknownType(@NotNull String type) {
		return "Unknown type '" + type + "'";
	}

	@NotNull
	public static String expectedPointerButGot(Type type) {
		return "Expected pointer but got '" + type + "'";
	}

	@NotNull
	public static String arraysAreImmutable() {
		return "Array variables are immutable";
	}

	@NotNull
	public static String expectedExpression() {
		return "Expected expression";
	}

	@NotNull
	public static String arrayIndexMustBeInt() {
		return "The index of an array must be an integer value";
	}

	@NotNull
	public static String expectedBoolExpression() {
		return "Expected bool expression";
	}

	@NotNull
	public static String expectedIntegerExpression() {
		return "Expected integer expression";
	}

	@NotNull
	public static String duplicateArgumentName(String name) {
		return "Duplicate definition of argument '" + name + "'";
	}

	@NotNull
	public static String breakContinueOnlyAllowedWithinWhileOrFor() {
		return "'break' and 'continue' are only allowed in 'for' or 'while' loops";
	}

	@NotNull
	public static String addressOfArray() {
		return "The address of an array is not supported";
	}

	@NotNull
	public static String expectedAddressableObject() {
		return "The address-of-operator only works on scalar variables or array elements";
	}

	@NotNull
	public static String expectedRootElement() {
		return "Expected typedef, global variable declaration or function declaration";
	}

	@NotNull
	public static String cantRedefineDefaultTypes() {
		return "Can't redefine default types";
	}

	@NotNull
	public static String typeAlreadyDefined(String name, Location location) {
		return "The type '" + name + "' has already been defined at " + location;
	}

	@NotNull
	public static String memberAlreadyDefinedAt(String name, Location location) {
		return "The member '" + name + "' has already been defined at " + location;
	}

	@NotNull
	public static String expectedStruct(String name) {
		return "Expected struct type, but got '" + name + "'";
	}

	@NotNull
	public static String structDoesNotHaveMember(String struct, String member) {
		return "Type '" + struct + "' does not have member '" + member + "'";
	}

	@NotNull
	public static String constantAlreadyDefinedAt(String name, Location location) {
		return "Constant '" + name + "' already defined at " + location;
	}

	@NotNull
	public static String unknownConstant(String name) {
		return "Unknown constant '" + name + "'";
	}

	@NotNull
	public static String expressionNotSupportedInConstant() {
		return "This expression is not supported for constant definitions";
	}

	@NotNull
	public static String expectedIntegerConstant() {
		return "Expected an integer constant > 0";
	}

	@NotNull
	public static String expected(String chr) {
		return "Expected " + chr;
	}

	@NotNull
	public static String expectedStatement() {
		return "Expected statement";
	}

	@NotNull
	public static String expectedStatementOrClosingBrace() {
		return "Expected statement or }";
	}

	@NotNull
	public static String elseWithoutIfdef() {
		return "#else without belonging #ifdef";
	}

	@NotNull
	public static String endifWithoutIfdef() {
		return "#endif without belonging #ifdef";
	}

	@NotNull
	public static String unclosedIfdef() {
		return "unclosed #ifdef";
	}

	@NotNull
	public static String noValidTypeSuffix(String text) {
		return "'" + text + "' is no valid type suffix for integer literals";
	}

	@NotNull
	public static String redundantCast(Type type) {
		return "The cast to " + type + " is redundant";
	}

	@NotNull
	public static String skippingAllAfterReturn() {
		return "Skipping all statements in a {}-block after a `return`";
	}

	@NotNull
	public static String duplicateElse(@NotNull Location elseLocation) {
		return "The #else at " + elseLocation + " must be closed with #endif before a new #else is allowed";
	}

	@NotNull
	public static String expressionIsAlways(boolean trueOrFalse) {
		return "Expression is always " + trueOrFalse;
	}

	@NotNull
	public static String unterminatedBlockComment() {
		return "Unterminated block comment starts here";
	}

	@NotNull
	public static String unterminatedCharacterLiteral() {
		return "Unterminated character literal starts here";
	}

	@NotNull
	public static String unterminatedStringLiteral() {
		return "Unterminated string literal starts here";
	}

	@NotNull
	public static String invalidCharLiteral() {
		return "A character literal only may contain exactly one character";
	}

	public static String divisionByZero() {
		return "Division by zero";
	}

	@NotNull
	public static String expectVarDeclarationOrAssignment() {
		return "Expected var declaration or assignment";
	}

	private static void functionWithType(String name, List<Type> argTypes, StringBuilder buffer) {
		buffer.append(name);
		buffer.append("(");
		boolean addSeparator = false;
		for (Type type : argTypes) {
			if (addSeparator) {
				buffer.append(", ");
			}
			buffer.append(type.toString());
			addSeparator = true;
		}
		buffer.append(")");
	}
}
