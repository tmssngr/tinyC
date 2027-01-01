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

        ; void _printUint@i64
        ;   rsp+0: arg number
        ;   rsp+20: var buffer
_printUint@i64:
        sub rsp, 40
        ; const pos.1{r0}, 20
        mov al, 20
        ; 33:2 while true
        jmp while_1
_printUint@i64.no_critical_edge_4:
        ; move pos.2{r0}, pos.3{r2}
        mov al, sil
while_1:
        ; move pos.3{r2}, pos.2{r0}
        mov sil, al
        ; sub pos.3{r2}, 1
        sub sil, 1
        ; move remainder.1{r5}, number.1{r1}
        mov r8, rdi
        ; move remainder.1{r0}, remainder.1{r5}
        mov rax, r8
        ; mod remainder.1{r3}, remainder.1{r0}, 10
        cqo
        mov rcx, 10
        idiv rcx
        ; move remainder.1{r5}, remainder.1{r3}
        mov r8, rdx
        ; move number.2{r0}, number.2{r1}
        mov rax, rdi
        ; div number.2{r0}, 10
        cqo
        mov rcx, 10
        idiv rcx
        ; move number.2{r1}, number.2{r0}
        mov rdi, rax
        ; cast t.5.1{r0}(u8), remainder.1{r5}(i64)
        mov al, r8b
        ; add digit.1{r0}, 48
        add al, 48
        ; cast t.7.1{r3}(i64), pos.3{r2}(u8)
        movzx rdx, sil
        ; addrof t.6.1{r4}, buffer
        lea rcx, [rsp+20]
        ; add t.6.2{r4}, t.7.1{r3}
        add rcx, rdx
        ; store [t.6.2{r4}], digit.1{r0}
        mov [rcx], al
        ; 39:3 if number == 0
        ; branch number.2{r1} notequals 0: _printUint@i64.no_critical_edge_4
        cmp rdi, 0
        jne _printUint@i64.no_critical_edge_4
        ; move t.8.2{r1}, t.8.2{r4}
        mov rdi, rcx
        ; const t.11.1{r0}, 20
        mov al, 20
        ; sub t.10.1{r0}, pos.3{r2}
        sub al, sil
        ; move t.10.1{r2}, t.10.1{r0}
        mov sil, al
        ; call _printStringLength@@u8@u8[t.8.2{r1}, t.10.1{r2}]
        call _printStringLength@@u8@u8
        add rsp, 40
        ret

        ; void _printIntLf@bool
        ;   rsp+0: arg value
_printIntLf@bool:
        sub rsp, 8
        ; const number.1{r0}, 0
        mov al, 0
        ; 48:2 if value
        ; branch value{r1} equals 0: if_3_end
        cmp dil, 0
        je if_3_end
        ; const number.3{r0}, 1
        mov al, 1
if_3_end:
        ; cast t.2.1{r1}(i64), number.2{r0}(u8)
        movzx rdi, al
        ; call _printIntLf@i64[t.2.1{r1}]
        call _printIntLf@i64
        add rsp, 8
        ret

        ; void _printIntLf@i64
        ;   rsp+24: arg number
_printIntLf@i64:
        sub rsp, 16
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        ; move number{r8}, number{r1}
        mov rbx, rdi
        ; branch number{r8} gteq 0: if_4_end
        cmp rbx, 0
        jge if_4_end
        ; const arg.0.0{r1}, 45
        mov dil, 45
        ; call _printChar@u8[arg.0.0{r1}]
        call _printChar@u8
        ; neg number.2{r0}, number{r8}
        mov rax, rbx
        neg rax
        ; move number.1{r8}, number.2{r0}
        mov rbx, rax
if_4_end:
        ; move number.1{r1}, number.1{r8}
        mov rdi, rbx
        ; call _printUint@i64[number.1{r1}]
        call _printUint@i64
        ; const arg.2.0{r1}, 10
        mov dil, 10
        ; call _printChar@u8[arg.2.0{r1}]
        call _printChar@u8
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
        jmp for_5
for_5_body:
        ; add length.3{r0}, 1
        add rax, 1
        ; add str.2{r1}, 1
        add rdi, 1
for_5:
        ; load t.2.1{r2}, [str.1{r1}]
        mov sil, [rdi]
        ; branch t.2.1{r2} notequals 0: for_5_body
        cmp sil, 0
        jne for_5_body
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

        ; void _main
        ;   rsp+32: var b.1
        ;   rsp+34: var c.1
        ;   rsp+35: var d.1
_main:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; begin initialize global variables
        ; const t.4.1{r0}, 0
        mov al, 0
        ; addrof a.5.1{r1}, nonBlockingEscapeState
        lea rdi, [var_0]
        ; store [a.5.1{r1}], t.4.1{r0}
        mov [rdi], al
        ; end initialize global variables
        ; const t.6.1{r1}, [string-1]
        lea rdi, [string_1]
        ; call _printString@@u8[t.6.1{r1}]
        call _printString@@u8
        ; const a.1{r8}, 1
        mov bx, 1
        ; const b.1{r0}, 2
        mov ax, 2
        ; lt t.7.1{r1}, a.1{r8}, b.1{r0}
        cmp bx, ax
        setl dil
        ; addrof memVarAddr{r9}, b.1
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], b.1{r0}
        mov [r12], ax
        ; call _printIntLf@bool[t.7.1{r1}]
        call _printIntLf@bool
        ; load b.1{r0}, [memVarAddr{r9}]
        mov ax, [r12]
        ; lt t.8.1{r1}, b.1{r0}, a.1{r8}
        cmp ax, bx
        setl dil
        ; call _printIntLf@bool[t.8.1{r1}]
        call _printIntLf@bool
        ; const t.9.1{r1}, [string-2]
        lea rdi, [string_2]
        ; call _printString@@u8[t.9.1{r1}]
        call _printString@@u8
        ; const c.1{r0}, 0
        mov al, 0
        ; const d.1{r1}, 128
        mov dil, 128
        ; lt t.10.1{r2}, c.1{r0}, d.1{r1}
        cmp al, dil
        setb sil
        ; addrof memVarAddr{r9}, c.1
        lea r12, [rsp+34]
        ; store [memVarAddr{r9}], c.1{r0}
        mov [r12], al
        ; addrof memVarAddr{r9}, d.1
        lea r12, [rsp+35]
        ; store [memVarAddr{r9}], d.1{r1}
        mov [r12], dil
        ; move t.10.1{r1}, t.10.1{r2}
        mov dil, sil
        ; call _printIntLf@bool[t.10.1{r1}]
        call _printIntLf@bool
        ; addrof memVarAddr{r9}, c.1
        lea r12, [rsp+34]
        ; load c.1{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; addrof memVarAddr{r9}, d.1
        lea r12, [rsp+35]
        ; load d.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; lt t.11.1{r2}, d.1{r0}, c.1{r1}
        cmp al, dil
        setb sil
        ; move t.11.1{r1}, t.11.1{r2}
        mov dil, sil
        ; call _printIntLf@bool[t.11.1{r1}]
        call _printIntLf@bool
        ; const t.12.1{r1}, [string-3]
        lea rdi, [string_3]
        ; call _printString@@u8[t.12.1{r1}]
        call _printString@@u8
        ; addrof memVarAddr{r9}, b.1
        lea r12, [rsp+32]
        ; load b.1{r0}, [memVarAddr{r9}]
        mov ax, [r12]
        ; lteq t.13.1{r1}, a.1{r8}, b.1{r0}
        cmp bx, ax
        setle dil
        ; call _printIntLf@bool[t.13.1{r1}]
        call _printIntLf@bool
        ; load b.1{r0}, [memVarAddr{r9}]
        mov ax, [r12]
        ; lteq t.14.1{r1}, b.1{r0}, a.1{r8}
        cmp ax, bx
        setle dil
        ; call _printIntLf@bool[t.14.1{r1}]
        call _printIntLf@bool
        ; const t.15.1{r1}, [string-4]
        lea rdi, [string_4]
        ; call _printString@@u8[t.15.1{r1}]
        call _printString@@u8
        ; addrof memVarAddr{r9}, c.1
        lea r12, [rsp+34]
        ; load c.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; addrof memVarAddr{r9}, d.1
        lea r12, [rsp+35]
        ; load d.1{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; lteq t.16.1{r2}, c.1{r0}, d.1{r1}
        cmp al, dil
        setbe sil
        ; move t.16.1{r1}, t.16.1{r2}
        mov dil, sil
        ; call _printIntLf@bool[t.16.1{r1}]
        call _printIntLf@bool
        ; addrof memVarAddr{r9}, c.1
        lea r12, [rsp+34]
        ; load c.1{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; addrof memVarAddr{r9}, d.1
        lea r12, [rsp+35]
        ; load d.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; lteq t.17.1{r2}, d.1{r0}, c.1{r1}
        cmp al, dil
        setbe sil
        ; move t.17.1{r1}, t.17.1{r2}
        mov dil, sil
        ; call _printIntLf@bool[t.17.1{r1}]
        call _printIntLf@bool
        ; const t.18.1{r1}, [string-5]
        lea rdi, [string_5]
        ; call _printString@@u8[t.18.1{r1}]
        call _printString@@u8
        ; addrof memVarAddr{r9}, b.1
        lea r12, [rsp+32]
        ; load b.1{r0}, [memVarAddr{r9}]
        mov ax, [r12]
        ; equals t.19.1{r1}, a.1{r8}, b.1{r0}
        cmp bx, ax
        sete dil
        ; call _printIntLf@bool[t.19.1{r1}]
        call _printIntLf@bool
        ; load b.1{r0}, [memVarAddr{r9}]
        mov ax, [r12]
        ; equals t.20.1{r1}, b.1{r0}, a.1{r8}
        cmp ax, bx
        sete dil
        ; call _printIntLf@bool[t.20.1{r1}]
        call _printIntLf@bool
        ; const t.21.1{r1}, [string-6]
        lea rdi, [string_6]
        ; call _printString@@u8[t.21.1{r1}]
        call _printString@@u8
        ; load b.1{r0}, [memVarAddr{r9}]
        mov ax, [r12]
        ; notequals t.22.1{r1}, a.1{r8}, b.1{r0}
        cmp bx, ax
        setne dil
        ; call _printIntLf@bool[t.22.1{r1}]
        call _printIntLf@bool
        ; load b.1{r0}, [memVarAddr{r9}]
        mov ax, [r12]
        ; notequals t.23.1{r1}, b.1{r0}, a.1{r8}
        cmp ax, bx
        setne dil
        ; call _printIntLf@bool[t.23.1{r1}]
        call _printIntLf@bool
        ; const t.24.1{r1}, [string-7]
        lea rdi, [string_7]
        ; call _printString@@u8[t.24.1{r1}]
        call _printString@@u8
        ; load b.1{r0}, [memVarAddr{r9}]
        mov ax, [r12]
        ; gteq t.25.1{r1}, a.1{r8}, b.1{r0}
        cmp bx, ax
        setge dil
        ; call _printIntLf@bool[t.25.1{r1}]
        call _printIntLf@bool
        ; load b.1{r0}, [memVarAddr{r9}]
        mov ax, [r12]
        ; gteq t.26.1{r1}, b.1{r0}, a.1{r8}
        cmp ax, bx
        setge dil
        ; call _printIntLf@bool[t.26.1{r1}]
        call _printIntLf@bool
        ; const t.27.1{r1}, [string-8]
        lea rdi, [string_8]
        ; call _printString@@u8[t.27.1{r1}]
        call _printString@@u8
        ; addrof memVarAddr{r9}, c.1
        lea r12, [rsp+34]
        ; load c.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; addrof memVarAddr{r9}, d.1
        lea r12, [rsp+35]
        ; load d.1{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; gteq t.28.1{r2}, c.1{r0}, d.1{r1}
        cmp al, dil
        setae sil
        ; move t.28.1{r1}, t.28.1{r2}
        mov dil, sil
        ; call _printIntLf@bool[t.28.1{r1}]
        call _printIntLf@bool
        ; addrof memVarAddr{r9}, c.1
        lea r12, [rsp+34]
        ; load c.1{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; addrof memVarAddr{r9}, d.1
        lea r12, [rsp+35]
        ; load d.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; gteq t.29.1{r2}, d.1{r0}, c.1{r1}
        cmp al, dil
        setae sil
        ; move t.29.1{r1}, t.29.1{r2}
        mov dil, sil
        ; call _printIntLf@bool[t.29.1{r1}]
        call _printIntLf@bool
        ; const t.30.1{r1}, [string-9]
        lea rdi, [string_9]
        ; call _printString@@u8[t.30.1{r1}]
        call _printString@@u8
        ; addrof memVarAddr{r9}, b.1
        lea r12, [rsp+32]
        ; load b.1{r0}, [memVarAddr{r9}]
        mov ax, [r12]
        ; gt t.31.1{r1}, a.1{r8}, b.1{r0}
        cmp bx, ax
        setg dil
        ; call _printIntLf@bool[t.31.1{r1}]
        call _printIntLf@bool
        ; load b.1{r0}, [memVarAddr{r9}]
        mov ax, [r12]
        ; gt t.32.1{r1}, b.1{r0}, a.1{r8}
        cmp ax, bx
        setg dil
        ; call _printIntLf@bool[t.32.1{r1}]
        call _printIntLf@bool
        ; const t.33.1{r1}, [string-10]
        lea rdi, [string_10]
        ; call _printString@@u8[t.33.1{r1}]
        call _printString@@u8
        ; addrof memVarAddr{r9}, c.1
        lea r12, [rsp+34]
        ; load c.1{r8}, [memVarAddr{r9}]
        mov bl, [r12]
        ; addrof memVarAddr{r9}, d.1
        lea r12, [rsp+35]
        ; load d.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; gt t.34.1{r1}, c.1{r8}, d.1{r0}
        cmp bl, al
        seta dil
        ; call _printIntLf@bool[t.34.1{r1}]
        call _printIntLf@bool
        ; load d.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; gt t.35.1{r1}, d.1{r0}, c.1{r8}
        cmp al, bl
        seta dil
        ; call _printIntLf@bool[t.35.1{r1}]
        call _printIntLf@bool
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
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

segment readable
        string_1 db '< (signed)', 0x0a, 0x00
        string_2 db '< (unsigned)', 0x0a, 0x00
        string_3 db '<= (signed)', 0x0a, 0x00
        string_4 db '<= (unsigned)', 0x0a, 0x00
        string_5 db '==', 0x0a, 0x00
        string_6 db '!=', 0x0a, 0x00
        string_7 db '>= (signed)', 0x0a, 0x00
        string_8 db '>= (unsigned)', 0x0a, 0x00
        string_9 db '> (signed)', 0x0a, 0x00
        string_10 db '> (unsigned)', 0x0a, 0x00

