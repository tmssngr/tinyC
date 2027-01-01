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

        ; u8 _next
_next:
        sub rsp, 8
        ; addrof a.1.1{r0}, global
        lea rax, [var_1]
        ; load copy.1{r0}, [a.1.1{r0}]
        mov al, [rax]
        ; move t.4.1{r1}, t.4.1{r0}
        mov dil, al
        ; add t.2.1{r1}, 1
        add dil, 1
        ; addrof a.5.1{r2}, global
        lea rsi, [var_1]
        ; store [a.5.1{r2}], t.2.1{r1}
        mov [rsi], dil
        ; 8:9 return copy
        add rsp, 8
        ret

        ; void _main
_main:
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        ; begin initialize global variables
        ; const t.1.1{r0}, 0
        mov al, 0
        ; addrof a.2.1{r1}, nonBlockingEscapeState
        lea rdi, [var_0]
        ; store [a.2.1{r1}], t.1.1{r0}
        mov [rdi], al
        ; addrof a.4.1{r1}, global
        lea rdi, [var_1]
        ; store [a.4.1{r1}], t.3.1{r0}
        mov [rdi], al
        ; end initialize global variables
        ; 12:2 while true
        jmp while_2
if_3_end:
        ; branch n.1{r8} gteq 2: while_2
        cmp bl, 2
        jae while_2
        ; const t.6.1{r1}, [string-2]
        lea rdi, [string_2]
        ; call _printString@@u8[t.6.1{r1}]
        call _printString@@u8
while_2:
        ; const t.5.1{r1}, [string-1]
        lea rdi, [string_1]
        ; call _printString@@u8[t.5.1{r1}]
        call _printString@@u8
        ; call n.1{r0} = _next[] -> u8
        call _next
        ; move n.1{r8}, n.1{r0}
        mov bl, al
        ; 15:3 if n == 3
        ; branch n.1{r8} notequals 3: if_3_end
        cmp bl, 3
        jne if_3_end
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
        ; variable 1: global (u8/1)
        var_1 rb 1

segment readable
        string_1 db 'loop', 0x0a, 0x00
        string_2 db '<2', 0x0a, 0x00

