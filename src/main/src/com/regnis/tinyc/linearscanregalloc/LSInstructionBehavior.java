package com.regnis.tinyc.linearscanregalloc;

import com.regnis.tinyc.*;
import com.regnis.tinyc.ast.*;
import com.regnis.tinyc.ir.*;

import java.util.*;

import org.jetbrains.annotations.*;

/**
 * @author Thomas Singer
 */
public final class LSInstructionBehavior {

	public interface Supplier {
		@NotNull
		List<RegisterBehavior> apply(@NotNull IRInstruction instruction);
	}

	public enum Behavior {
		BlockInput,
		TruncateInput
	}

	public record RegisterBehavior(int register, @NotNull Behavior behavior) {
		public RegisterBehavior {
			Utils.assertTrue(register >= 0);
		}
	}

	public static final class X86BehaviorSupplier implements Supplier {
		private final X86Registers x86Registers;

		public X86BehaviorSupplier(@NotNull X86Registers x86Registers) {
			this.x86Registers = x86Registers;
		}

		@Override
		@NotNull
		public List<RegisterBehavior> apply(@NotNull IRInstruction instruction) {
			if (instruction instanceof IRBinary binary) {
				final IRVar left = binary.left();
				final IRValue right = binary.right();
				final IRVar target = binary.target();
				final IRVar rightVar = right.var();
				final int rax = x86Registers.rax();
				final int rcx = x86Registers.rcx();
				final int rdx = x86Registers.rdx();
				switch (binary.op()) {
				// https://www.felixcloutier.com/x86/idiv
				case Div -> {
					// (rdx rax) / %reg -> rax
					expectRegister(left, rax);
					expectRegister(target, rax);
					if (rightVar != null) {
						return List.of(new RegisterBehavior(rdx, Behavior.BlockInput));
					}
					return List.of(new RegisterBehavior(rdx, Behavior.BlockInput),
					               new RegisterBehavior(rcx, Behavior.BlockInput));
				}
				case Mod -> {
					// (rdx rax) % %reg -> rdx
					expectRegister(left, rax);
					expectRegister(target, rdx);
					if (rightVar != null) {
						return List.of(new RegisterBehavior(rdx, Behavior.TruncateInput));
					}
					return List.of(new RegisterBehavior(rdx, Behavior.TruncateInput),
					               new RegisterBehavior(rcx, Behavior.BlockInput));
				}
				case ShiftLeft, ShiftRight -> {
					if (rightVar != null) {
						expectRegister(rightVar, rcx);
					}
				}
				}
			}
			return List.of();
		}

		private static void expectRegister(IRVar target, int expectedReg) {
			Utils.assertTrue(target.scope() == VariableScope.register);
			Utils.assertTrue(target.index() == expectedReg);
		}
	}
}
