package com.regnis.tinyc.linearscanregalloc;

import com.regnis.tinyc.*;
import com.regnis.tinyc.ir.*;

import java.util.*;

import org.jetbrains.annotations.*;

/**
 * @author Thomas Singer
 */
final class LSInterval {

	public static int getFirstIntersection(LSInterval interval1, LSInterval interval2) {
		return LSRange.getFirstIntersection(interval1.ranges, interval2.ranges);
	}

	static LSInterval testVar(@NotNull IRVar var, @NotNull List<LSRange> ranges, @NotNull List<LSUse> uses) {
		return testVar(var, -1, ranges, uses);
	}

	static LSInterval testVar(@NotNull IRVar var, int register, @NotNull List<LSRange> ranges, @NotNull List<LSUse> uses) {
		return new LSInterval(var, register, ranges, uses);
	}

	static LSInterval testFixed(int reg, @NotNull List<LSRange> ranges) {
		return new LSInterval(null, reg, ranges, List.of());
	}

	private final List<LSRange> ranges = new ArrayList<>();
	private final List<LSUse> uses = new ArrayList<>();
	private final IRVar var;

	private int register;
	private int registerHint = -1;
	private LSInterval nextSplit;

	@SuppressWarnings("CopyConstructorMissesField")
	public LSInterval(@NotNull LSInterval interval) {
		ranges.addAll(interval.ranges);
		uses.addAll(interval.uses);
		var = interval.var;
		registerHint = interval.registerHint;
		Utils.assertTrue(interval.register < 0);
		register = -1;
		Utils.assertTrue(interval.nextSplit == null);
	}

	public LSInterval(@NotNull IRVar var) {
		this.var = var;
		this.register = -1;
	}

	public LSInterval(int register) {
		Utils.assertTrue(register >= 0);
		this.register = register;
		var = null;
	}

	private LSInterval(@Nullable IRVar var, int register, @NotNull List<LSRange> ranges, @NotNull List<LSUse> uses) {
		Utils.assertTrue(ranges.size() > 0);
		int allowRangeFrom = -1; // argument-ranges can start at -1
		for (LSRange range : ranges) {
			Utils.assertTrue(range.from() >= allowRangeFrom);
			allowRangeFrom = range.to();
		}
		for (LSUse use : uses) {
			Utils.assertTrue(LSRange.contains(use.pos(), ranges, true));
		}
		this.var = var;
		this.register = register;
		this.ranges.addAll(ranges);
		this.uses.addAll(uses);
	}

	@Override
	public String toString() {
		return getName() + " " + ranges;
	}

	public String toDebugString() {
		final StringBuilder buffer = new StringBuilder();
		buffer.append(var());
		buffer.append("' ");
		buffer.append(var().type());
		buffer.append(" ");
		buffer.append(getFrom());
		buffer.append("...");
		buffer.append(getTo());
		if (registerHint >= 0) {
			buffer.append(" (rh=");
			buffer.append(registerHint);
			buffer.append(")");
		}
		return buffer.toString();
	}

	@NotNull
	public String getName() {
		final StringBuilder buffer = new StringBuilder();
		if (var != null) {
			buffer.append(var);
			if (register >= 0) {
				buffer.append("(r");
				buffer.append(register);
				buffer.append(")");
			}
		}
		else {
			buffer.append("r");
			buffer.append(register);
		}
		return buffer.toString();
	}

	@NotNull
	public IRVar var() {
		return var;
	}

	@Nullable
	public IRVar varNullable() {
		return var;
	}

	public int register() {
		return register;
	}

	@NotNull
	public List<LSRange> ranges() {
		return Collections.unmodifiableList(ranges);
	}

	@NotNull
	public List<LSUse> uses() {
		return Collections.unmodifiableList(uses);
	}

	@NotNull
	public String rangesAsString(int max, Collection<LSIntervalFactory.Indices> blockIndices) {
		for (LSIntervalFactory.Indices indices : blockIndices) {
			max = Math.max(max, indices.end() + 1);
		}
		for (LSRange range : ranges) {
			max = Math.max(max, range.to());
		}

		final StringBuilder buffer = new StringBuilder();
		debugPositions(max, buffer);

		for (LSIntervalFactory.Indices index : blockIndices) {
			buffer.setCharAt(index.start(), '|');
		}

		for (LSRange range : ranges) {
			final char ch = var != null ? '=' : '#';
			for (int i = Math.max(range.from(), 0); i < range.to(); i++) {
				buffer.setCharAt(i, ch);
			}
		}
		for (LSUse use : uses) {
			buffer.setCharAt(use.pos(), use.asChar());
		}

		buffer.append("\t");
		buffer.append(ranges);
		if (uses.size() > 0) {
			buffer.append("; ");
			buffer.append(uses);
		}
		return buffer.toString();
	}

	public void add(int from, int to) {
		Utils.assertTrue(from >= 0);
		Utils.assertTrue(from < to);

		if (ranges.size() > 0) {
			final LSRange firstRange = ranges.getFirst();
			if (firstRange.from() == from) {
				Utils.assertTrue(to <= firstRange.to());
				return;
			}

			Utils.assertTrue(to <= firstRange.from());
			if (to == firstRange.from()) {
				ranges.set(0, new LSRange(from, firstRange.to()));
				return;
			}
		}

		final LSRange range = new LSRange(from, to);
		ranges.addFirst(range);
	}

	public int getFrom() {
		if (ranges.isEmpty()) {
			return -1;
		}
		return ranges.getFirst().from();
	}

	public int getTo() {
		if (ranges.isEmpty()) {
			return -1;
		}
		return ranges.getLast().to();
	}

	public boolean contains(int pos) {
		return LSRange.contains(pos, ranges, false);
	}

	public void setRegister(int register) {
		this.register = register;
	}

	@NotNull
	public LSInterval truncateAndSplit(int pos) {
		Utils.assertTrue(var != null);

		final Pair<List<LSRange>, List<LSRange>> split = LSRange.split(pos, ranges);
		final List<LSRange> firstRanges = split.first();
		Utils.assertTrue(firstRanges.size() > 0);
		final List<LSRange> lastRanges = split.second();
		Utils.assertTrue(lastRanges.size() > 0);

		final int actualSplitPos = lastRanges.getFirst().from();

		this.ranges.clear();
		this.ranges.addAll(firstRanges);

		final List<LSUse> subUses = new ArrayList<>();
		for (LSUse use : uses) {
			final int usePos = use.pos();
			if (usePos >= actualSplitPos) {
				subUses.add(use);
			}
		}

		for (int i = 0; i < subUses.size(); i++) {
			this.uses.removeLast();
		}

		final LSInterval splitOffInterval = new LSInterval(var, -1, lastRanges, subUses);
		splitOffInterval.nextSplit = nextSplit;
		nextSplit = splitOffInterval;
		return splitOffInterval;
	}

	public int getFreeUntil(int pos) {
		Utils.assertTrue(isFixed());
		return LSRange.getFreeUntil(pos, ranges);
	}

	@Nullable
	public LSUse getUsedNext(int pos) {
		Utils.assertTrue(var != null);
		for (LSUse use : uses) {
			final int usePos = use.pos();
			if (usePos >= pos) {
				return use;
			}
		}
		return null;
	}

	/**
	 * The position of the first use that requires an even working register, or -1 if none.
	 */
	public int firstEvenUsePos() {
		for (LSUse use : uses) {
			if (use.constraint() == LSUse.RegisterConstraint.EVEN_WORKING) {
				return use.pos();
			}
		}
		return -1;
	}

	/**
	 * The position of the first use with a register constraint, or -1 if none.
	 */
	public int firstConstrainedUsePos() {
		for (LSUse use : uses) {
			if (use.constraint() != LSUse.RegisterConstraint.NONE) {
				return use.pos();
			}
		}
		return -1;
	}

	public void truncateFirstRangeTo(int pos) {
		Utils.assertTrue(pos >= 0);
		Utils.assertTrue(ranges.size() > 0);
		final LSRange firstRange = ranges.getFirst();
		Utils.assertTrue(pos < firstRange.to());
		ranges.set(0, new LSRange(pos, firstRange.to()));
	}

	public void addReadUse(int pos, LSUse.RegisterConstraint constraint) {
		Utils.assertTrue(pos >= 0);
		Utils.assertTrue(var != null);
		if (uses.size() > 0) {
			final LSUse first = uses.getFirst();
			if (first.pos() == pos) {
				Utils.assertTrue(first.write());
				uses.set(0, LSUse.readWrite(pos, first.constraint().combine(constraint)));
				return;
			}
			Utils.assertTrue(pos < first.pos());
		}
		uses.addFirst(LSUse.read(pos, constraint));
	}

	public void addWritePos(int pos, LSUse.RegisterConstraint constraint) {
		Utils.assertTrue(pos >= 0);
		Utils.assertTrue(var != null);
		if (uses.size() > 0) {
			final LSUse first = uses.getFirst();
			Utils.assertTrue(pos < first.pos());
		}
		uses.addFirst(LSUse.write(pos, constraint));
	}

	public void constrainUses(LSUse.RegisterConstraint constraint) {
		for (int i = 0; i < uses.size(); i++) {
			final LSUse use = uses.get(i);
			uses.set(i, new LSUse(use.pos(), use.read(), use.write(), use.constraint().combine(constraint)));
		}
	}

	public int getRegisterHint() {
		return registerHint;
	}

	public void setRegisterHint(int registerHint) {
		this.registerHint = registerHint;
	}

	@Nullable
	public LSUse getUseBefore(int end) {
		LSUse prev = null;
		for (LSUse use : uses) {
			if (use.pos() >= end) {
				break;
			}
			prev = use;
		}
		return prev;
	}

	@Nullable
	public LSInterval getSubInterval(int pos, boolean read, boolean write) {
		return getSubInterval(this, pos, read, write);
	}

	@Nullable
	public Pair<IRVar, IRVar> getTransitionAt(int pos, @NotNull IRVar var) {
		Utils.assertTrue(var.equals(this.var));

		LSInterval prev = this;
		for (LSInterval next = nextSplit; next != null; prev = next, next = prev.nextSplit) {
			final int nextFrom = next.getFrom();
			if (prev.getTo() < nextFrom) {
				continue;
			}
			if (pos < nextFrom) {
				break;
			}
			if (pos == nextFrom) {
				if (prev.register == next.register) {
					return null;
				}
				return createTransition(prev.register, next.register, var);
			}
		}
		return null;
	}

	@Nullable
	public Pair<IRVar, IRVar> getTransitionFromTo(int from, int to, @NotNull IRVar var) {
		Utils.assertTrue(var.equals(this.var));

		// shortcut
		if (nextSplit == null) {
			Utils.assertTrue(isBetweenFromAndTo(from));
			Utils.assertTrue(isBetweenFromAndTo(to));
			return null;
		}

		final LSInterval fromInterval = getInterval(from);
		final LSInterval toInterval = getInterval(to);
		if (fromInterval.register == toInterval.register) {
			return null;
		}

		return createTransition(fromInterval.register, toInterval.register, var);
	}

	public boolean containsSpill() {
		for (LSInterval interval = this; interval != null; interval = interval.nextSplit) {
			if (interval.register < 0) {
				return true;
			}
		}
		return false;
	}

	@Nullable
	public LSInterval getNextSplit() {
		return nextSplit;
	}

	public int getFreeUntil(LSInterval interval) {
		return LSRange.getIntersectionFreeUntil(ranges, interval.ranges);
	}

	/**
	 * Whether this interval must start at an even register, e.g. to hold a pointer (an address).
	 *
	 * <p>The even-boundary split makes every even use the first use of its own interval, so the
	 * first use alone usually decides the even requirement. The exception is an even use that sits
	 * at the very end of the interval: it cannot be split off into its own node, so it forces the
	 * whole interval to be even.
	 */
	public boolean requiresEvenRegister() {
		final LSUse firstUse = getUsedNext(0);
		if (firstUse != null && firstUse.constraint() == LSUse.RegisterConstraint.EVEN_WORKING) {
			return true;
		}
		final int firstEvenUse = firstEvenUsePos();
		return firstEvenUse >= 0 && firstEvenUse >= getTo();
	}

	/**
	 * Whether this interval must use one of the working registers 0-15.
	 */
	public boolean requiresWorkingRegister() {
		final LSUse firstUse = getUsedNext(0);
		if (firstUse != null && firstUse.constraint() != LSUse.RegisterConstraint.NONE) {
			return true;
		}
		final int firstConstrainedUse = firstConstrainedUsePos();
		return firstConstrainedUse >= 0 && firstConstrainedUse >= getTo();
	}

	@NotNull
	private Pair<IRVar, IRVar> createTransition(int registerFrom, int registerTo, @NotNull IRVar var) {
		Utils.assertTrue(registerFrom != registerTo);

		final IRVar from = registerFrom >= 0 ? var.asRegister(registerFrom) : var;
		final IRVar to = registerTo >= 0 ? var.asRegister(registerTo) : var;
		return new Pair<>(from, to);
	}

	private LSInterval getInterval(int pos) {
		LSInterval interval = this;
		while (interval != null) {
			if (interval.isBetweenFromAndTo(pos)) {
				return interval;
			}

			interval = interval.nextSplit;
		}

		throw new IllegalStateException("No interval found at " + pos);
	}

	private boolean isBetweenFromAndTo(int pos) {
		return getFrom() <= pos && pos <= getTo();
	}

	private boolean isFixed() {
		return var == null;
	}

	@Nullable
	private static LSInterval getSubInterval(LSInterval interval, int pos, boolean read, boolean write) {
		for (; interval != null; interval = interval.nextSplit) {
			final int from = interval.getFrom();
			if (from == pos && write) {
				return interval;
			}
			if (pos <= from) {
				break;
			}

			final int to = interval.getTo();
			if (pos < to) {
				return interval;
			}

			if (read && pos == to) {
				return interval;
			}
		}
		return null;
	}

	private static void debugPositions(int max, StringBuilder buffer) {
		for (int i = 0; i <= max; i++) {
			buffer.append(i % 10 == 0
					              ? ':'
					              : i % 2 == 0
							              ? '.'
							              : ' ');
		}
	}
}
