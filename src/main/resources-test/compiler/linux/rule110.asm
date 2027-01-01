format ELF64 executable 3
segment executable
entry _start

_start:
        call _main
        mov rax, 60         ; sys_exit
        xor rdi, rdi        ; exit code 0
        syscall

        ; void _printString@@u8
        ;   rsp+24: arg str
_printString@@u8:
        sub rsp, 16
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        ; move str{r8}, str{r1}
        mov rbx, rdi
        ; call length.1{r0} = _strlen@@u8[str{r1}] -> i64
        call _strlen@@u8
        ; move str{r1}, str{r8}
        mov rdi, rbx
        ; move length.1{r2}, length.1{r0}
        mov rsi, rax
        ; call _printStringLength@@u8@i64[str{r1}, length.1{r2}]
        call _printStringLength@@u8@i64
        ; restore clobbered non-volatile registers
        pop rbx
        pop r10
        pop r9
        add rsp, 16
        ret

        ; void _printChar@u8
        ;   rsp+32: arg chr
_printChar@u8:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; addrof memVarAddr{r9}, chr
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], chr{r1}
        mov [r12], dil
        ; move t.1.1{r1}, t.1.1{r9}
        mov rdi, r12
        ; const arg.0.1{r2}, 1
        mov sil, 1
        ; call _printStringLength@@u8@u8[t.1.1{r1}, arg.0.1{r2}]
        call _printStringLength@@u8@u8
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
        ret

        ; i64 _strlen@@u8
        ;   rsp+0: arg str
_strlen@@u8:
        sub rsp, 8
        ; const length.1{r0}, 0
        mov rax, 0
        ; 73:2 for *str != 0
        jmp for_1
for_1_body:
        ; add length.3{r0}, 1
        add rax, 1
        ; add str.2{r1}, 1
        add rdi, 1
for_1:
        ; load t.2.1{r2}, [str.1{r1}]
        mov sil, [rdi]
        ; branch t.2.1{r2} notequals 0: for_1_body
        cmp sil, 0
        jne for_1_body
        ; 76:9 return length
        add rsp, 8
        ret

        ; void _printStringLength@@u8@u8
        ;   rsp+0: arg str
        ;   rsp+8: arg length
_printStringLength@@u8@u8:
        sub rsp, 24
        ; cast t.2.1{r2}(i64), length{r2}(u8)
        movzx rsi, sil
        ; call _printStringLength@@u8@i64[str{r1}, t.2.1{r2}]
        call _printStringLength@@u8@i64
        add rsp, 24
        ret

        ; void _printBoard
_printBoard:
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        ; const arg.0.0{r1}, 124
        mov dil, 124
        ; call _printChar@u8[arg.0.0{r1}]
        call _printChar@u8
        ; const i.1{r0}, 0
        mov al, 0
        ; 11:2 for i < 30
        ; move i.2{r8}, i.1{r0}
        mov bl, al
        jmp for_2
for_2_body:
        ; 12:3 if [...] == 0
        ; cast t.3.1{r0}(i64), i.2{r8}(u8)
        movzx rax, bl
        ; addrof t.2.1{r1}, board
        lea rdi, [var_1]
        ; add t.2.2{r1}, t.3.1{r0}
        add rdi, rax
        ; load t.1.1{r0}, [t.2.2{r1}]
        mov al, [rdi]
        ; branch t.1.1{r0} equals 0: if_3_then
        cmp al, 0
        je if_3_then
        ; const arg.1.0{r1}, 42
        mov dil, 42
        ; call _printChar@u8[arg.1.0{r1}]
        call _printChar@u8
        jmp for_2_continue
if_3_then:
        ; const arg.2.0{r1}, 32
        mov dil, 32
        ; call _printChar@u8[arg.2.0{r1}]
        call _printChar@u8
for_2_continue:
        ; move i.4{r0}, i.2{r8}
        mov al, bl
        ; add i.4{r0}, 1
        add al, 1
        ; move i.2{r8}, i.4{r0}
        mov bl, al
for_2:
        ; branch i.2{r8} lt 30: for_2_body
        cmp bl, 30
        jb for_2_body
        ; const t.4.1{r1}, [string-1]
        lea rdi, [string_1]
        ; call _printString@@u8[t.4.1{r1}]
        call _printString@@u8
        ; restore clobbered non-volatile registers
        pop rbx
        pop r10
        pop r9
        ret

        ; void _main
_main:
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        ; begin initialize global variables
        ; const t.4.1{r0}, 0
        mov al, 0
        ; addrof a.5.1{r1}, nonBlockingEscapeState
        lea rdi, [var_0]
        ; store [a.5.1{r1}], t.4.1{r0}
        mov [rdi], al
        ; end initialize global variables
        ; 23:2 for i < 30
        jmp for_4
for_4_body:
        ; const t.6.1{r1}, 0
        mov dil, 0
        ; cast t.8.1{r2}(i64), i.2{r0}(u8)
        movzx rsi, al
        ; addrof t.7.1{r3}, board
        lea rdx, [var_1]
        ; add t.7.2{r3}, t.8.1{r2}
        add rdx, rsi
        ; store [t.7.2{r3}], t.6.1{r1}
        mov [rdx], dil
        ; add i.5{r0}, 1
        add al, 1
for_4:
        ; branch i.2{r0} lt 30: for_4_body
        cmp al, 30
        jb for_4_body
        ; const t.9.1{r0}, 1
        mov al, 1
        ; const t.11.1{r1}, 29
        mov rdi, 29
        ; addrof t.10.1{r2}, board
        lea rsi, [var_1]
        ; add t.10.2{r2}, t.11.1{r1}
        add rsi, rdi
        ; store [t.10.2{r2}], t.9.1{r0}
        mov [rsi], al
        ; call _printBoard[]
        call _printBoard
        ; const i.3{r0}, 0
        mov al, 0
        ; 30:2 for i < 28
        ; move i.4{r8}, i.3{r0}
        mov bl, al
        jmp for_5
for_5_body:
        ; const t.15.1{r0}, 0
        mov rax, 0
        ; addrof t.14.1{r1}, board
        lea rdi, [var_1]
        ; add t.14.2{r1}, t.15.1{r0}
        add rdi, rax
        ; load t.13.1{r0}, [t.14.2{r1}]
        mov al, [rdi]
        ; shiftleft t.12.1{r0}, 1
        shl al, 1
        ; const t.18.1{r1}, 1
        mov rdi, 1
        ; addrof t.17.1{r2}, board
        lea rsi, [var_1]
        ; add t.17.2{r2}, t.18.1{r1}
        add rsi, rdi
        ; load t.16.1{r1}, [t.17.2{r2}]
        mov dil, [rsi]
        ; or pattern.1{r0}, t.16.1{r1}
        or al, dil
        ; const j.1{r1}, 1
        mov dil, 1
        ; 32:3 for j < 29
        jmp for_6
for_6_body:
        ; shiftleft t.20.1{r0}, 1
        shl al, 1
        ; and t.19.1{r0}, 7
        and al, 7
        ; move t.24.1{r2}, j.2{r1}
        mov sil, dil
        ; add t.24.1{r2}, 1
        add sil, 1
        ; cast t.23.1{r2}(i64), t.24.1{r2}(u8)
        movzx rsi, sil
        ; addrof t.22.1{r3}, board
        lea rdx, [var_1]
        ; add t.22.2{r3}, t.23.1{r2}
        add rdx, rsi
        ; load t.21.1{r2}, [t.22.2{r3}]
        mov sil, [rdx]
        ; or pattern.3{r0}, t.21.1{r2}
        or al, sil
        ; const t.27.1{r2}, 110
        mov sil, 110
        ; move pattern.3{r4}, pattern.3{r0}
        mov cl, al
        ; shiftright t.26.1{r2}, pattern.3{r4}
        shr sil, cl
        ; and t.25.1{r2}, 1
        and sil, 1
        ; cast t.29.1{r3}(i64), j.2{r1}(u8)
        movzx rdx, dil
        ; addrof t.28.1{r4}, board
        lea rcx, [var_1]
        ; add t.28.2{r4}, t.29.1{r3}
        add rcx, rdx
        ; store [t.28.2{r4}], t.25.1{r2}
        mov [rcx], sil
        ; add j.3{r1}, 1
        add dil, 1
for_6:
        ; branch j.2{r1} lt 29: for_6_body
        cmp dil, 29
        jb for_6_body
        ; call _printBoard[]
        call _printBoard
        ; move i.7{r0}, i.4{r8}
        mov al, bl
        ; add i.7{r0}, 1
        add al, 1
        ; move i.4{r8}, i.7{r0}
        mov bl, al
for_5:
        ; branch i.4{r8} lt 28: for_5_body
        cmp bl, 28
        jb for_5_body
        ; restore clobbered non-volatile registers
        pop rbx
        pop r10
        pop r9
        ret

        ; void _printStringLength@@u8@i64
_printStringLength@@u8@i64:
        mov rdx, rsi
        mov rsi, rdi
        mov rdi, 1
        mov rax, 1
        syscall
        ret

segment readable writable
        ; variable 0: nonBlockingEscapeState (u8/1)
        var_0 rb 1
        ; variable 1: board[] (u8*/30)
        var_1 rb 30

segment readable
        string_1 db '|', 0x0a, 0x00

