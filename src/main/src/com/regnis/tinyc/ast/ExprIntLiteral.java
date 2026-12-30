package com.regnis.tinyc.ast;

import com.regnis.tinyc.*;

import java.util.*;

import org.jetbrains.annotations.*;

/**
 * @author Thomas Singer
 */
public record ExprIntLiteral(int value, @Nullable Type type, @NotNull Location location) implements Expression {

	public static ExprIntLiteral of(int value, @NotNull Type type, @NotNull Location location) {
		if (!Type.isWithinBounds(value, type)) {
			throw new SyntaxException(Messages.integerLiteralDoesNotFit(value, type), location);
		}
		return new ExprIntLiteral(value, type, location);
	}

	public ExprIntLiteral(int value, @NotNull Location location) {
		this(value, null, location);
	}

	@NotNull
	@Override
	public String toUserString() {
		return String.valueOf(value);
	}

	@NotNull
	@Override
	public Type typeNotNull() {
		return Objects.requireNonNull(type);
	}
}
