package com.regnis.tinyc;

import java.io.*;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.*;
import java.util.function.*;

import org.jetbrains.annotations.*;

/**
 * @author Thomas Singer
 */
public class Utils {

	public static final boolean IS_WINDOWS = File.separatorChar == '\\';

	public static void assertTrue(boolean value) {
		assertTrue(value, "");
	}

	public static void assertTrue(boolean value, String msg) {
		if (!value) {
			throw new IllegalStateException(msg);
		}
	}

	@Nullable
	public static <E> E getLastOrNull(List<E> list) {
		if (list.isEmpty()) {
			return null;
		}
		return list.getLast();
	}

	public static String toHex(long value, int digits) {
		final StringBuilder buffer = new StringBuilder();
		toHex(value, digits, buffer);
		return buffer.toString();
	}

	public static void toHex(long value, int digits, StringBuilder buffer) {
		if (digits < 1) {
			return;
		}

		if (digits > 1) {
			toHex(value >> 4, digits - 1, buffer);
		}
		buffer.append("0123456789abcdef".charAt((int)value & 0xF));
	}

	public static String escape(String text) {
		final StringBuilder buffer = new StringBuilder();
		buffer.append('"');
		for (int i = 0; i < text.length(); i++) {
			final char chr = text.charAt(i);
			switch (chr) {
			case 0 -> buffer.append("\\0");
			case '\n' -> buffer.append("\\n");
			case '"' -> buffer.append("\\\"");
			case '\\' -> buffer.append("\\\\");
			default -> {
				if (chr < 0x20 || chr >= 0x80) {
					buffer.append("\\u");
					toHex(chr, 4, buffer);
				}
				else {
					buffer.append(chr);
				}
			}
			}
		}
		buffer.append('"');
		return buffer.toString();
	}

	public static boolean isInInterval(int value, int min, int max) {
		return min <= value && value <= max;
	}

	public static <E> int binarySearch(E element, List<E> list, ToIntFunction<E> function) {
		final int key = function.applyAsInt(element);

		int low = 0;
		int high = list.size() - 1;
		while (low <= high) {
			final int mid = (low + high) >>> 1;

			final E e = list.get(mid);
			final int midVal = function.applyAsInt(e);

			if (midVal < key) {
				low = mid + 1;
			}
			else if (midVal > key) {
				high = mid - 1;
			}
			else {
				return mid;
			}
		}
		return low;
	}

	@NotNull
	public static Path replaceExtensionWith(Path path, String subdir, String extension) {
		final String fileName = path.getFileName().toString();
		final int dotIndex = fileName.lastIndexOf('.');
		final String derivedName = dotIndex > 1 ? fileName.substring(0, dotIndex) + extension
				: fileName + extension;
		return path.resolveSibling(subdir + derivedName);
	}

	static int execute(ProcessBuilder processBuilder) throws IOException, InterruptedException {
		final long start = System.currentTimeMillis();
		final Process process = processBuilder.start();
		final long stop = System.currentTimeMillis();
		System.out.println(processBuilder.command().getFirst() + ": " + (stop - start) + "ms");
		if (!process.waitFor(5, TimeUnit.SECONDS)) {
			process.destroy();
		}
		return process.exitValue();
	}
}
