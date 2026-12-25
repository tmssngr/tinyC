package com.regnis.tinyc.linearscanregalloc;

import com.regnis.tinyc.*;

import org.jetbrains.annotations.*;

/**
 * @author Thomas Singer
 */
public record LSUse(int pos, boolean read, boolean write, RegisterConstraint constraint) {
	public enum RegisterConstraint {
		NONE(0),
		WORKING(1),
		EVEN_WORKING(2);

		private final int strength;

		RegisterConstraint(int strength) {
			this.strength = strength;
		}

		public RegisterConstraint combine(RegisterConstraint other) {
			return strength >= other.strength ? this : other;
		}

		boolean isStrongerThan(RegisterConstraint other) {
			return strength > other.strength;
		}
	}

	public static LSUse write(int pos) {
		return write(pos, RegisterConstraint.NONE);
	}

	public static LSUse write(int pos, RegisterConstraint constraint) {
		return new LSUse(pos, false, true, constraint);
	}

	public static LSUse read(int pos) {
		return read(pos, RegisterConstraint.NONE);
	}

	public static LSUse read(int pos, RegisterConstraint constraint) {
		return new LSUse(pos, true, false, constraint);
	}

	public static LSUse readWrite(int pos) {
		return readWrite(pos, RegisterConstraint.NONE);
	}

	public static LSUse readWrite(int pos, RegisterConstraint constraint) {
		return new LSUse(pos, true, true, constraint);
	}

	public LSUse {
		Utils.assertTrue(pos >= 0);
	}

	@NotNull
	@Override
	public String toString() {
		final StringBuilder buffer = new StringBuilder();
		buffer.append(pos);
		buffer.append(asChar());
		return buffer.toString();
	}

	public char asChar() {
		if (!write) {
			return 'R';
		}
		if (!read) {
			return 'W';
		}
		return 'X';
	}
}
