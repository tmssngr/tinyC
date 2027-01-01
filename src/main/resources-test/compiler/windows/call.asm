format pe64 console
include 'win64ax.inc'

STD_IN_HANDLE = -10
STD_OUT_HANDLE = -11
STD_ERR_HANDLE = -12

entry start

section '.text' code readable executable

start:
        ; alignment
        and rsp, -16
        call init
        call _main
        mov rcx, 0
        sub rsp, 0x20
        call [ExitProcess]

        ; void _printChar@u8
        ;   rsp+64: arg chr
_printChar@u8:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; addrof memVarAddr{r7}, chr
        lea r12, [rsp+64]
        ; store [memVarAddr{r7}], chr{r1}
        mov [r12], cl
        ; move t.1.1{r1}, t.1.1{r7}
        mov rcx, r12
        ; const arg.0.1{r2}, 1
        mov dl, 1
        ; call _printStringLength@@u8@u8[t.1.1{r1}, arg.0.1{r2}]
        call _printStringLength@@u8@u8
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; void _printUint@i64
        ;   rsp+80: arg number
        ;   rsp+40: var buffer
_printUint@i64:
        sub rsp, 40
        sub rsp, 32
        ; const pos.1{r0}, 20
        mov al, 20
        ; 33:2 while true
        ; move number.1{r3}, number{r1}
        mov r8, rcx
        jmp while_1
_printUint@i64.no_critical_edge_4:
        ; move pos.2{r0}, pos.3{r4}
        mov al, r9b
while_1:
        ; move pos.3{r4}, pos.2{r0}
        mov r9b, al
        ; sub pos.3{r4}, 1
        sub r9b, 1
        ; move remainder.1{r5}, number.1{r3}
        mov r10, r8
        ; move remainder.1{r0}, remainder.1{r5}
        mov rax, r10
        ; mod remainder.1{r2}, remainder.1{r0}, 10
        cqo
        mov rcx, 10
        idiv rcx
        ; move remainder.1{r5}, remainder.1{r2}
        mov r10, rdx
        ; move number.2{r0}, number.2{r3}
        mov rax, r8
        ; div number.2{r0}, 10
        cqo
        mov rcx, 10
        idiv rcx
        ; move number.2{r3}, number.2{r0}
        mov r8, rax
        ; cast t.5.1{r0}(u8), remainder.1{r5}(i64)
        mov al, r10b
        ; add digit.1{r0}, 48
        add al, 48
        ; cast t.7.1{r1}(i64), pos.3{r4}(u8)
        movzx rcx, r9b
        ; addrof t.6.1{r2}, buffer
        lea rdx, [rsp+40]
        ; add t.6.2{r2}, t.7.1{r1}
        add rdx, rcx
        ; store [t.6.2{r2}], digit.1{r0}
        mov [rdx], al
        ; 39:3 if number == 0
        ; branch number.2{r3} notequals 0: _printUint@i64.no_critical_edge_4
        cmp r8, 0
        jne _printUint@i64.no_critical_edge_4
        ; move t.8.2{r1}, t.8.2{r2}
        mov rcx, rdx
        ; const t.11.1{r0}, 20
        mov al, 20
        ; move t.10.1{r2}, t.11.1{r0}
        mov dl, al
        ; sub t.10.1{r2}, pos.3{r4}
        sub dl, r9b
        ; call _printStringLength@@u8@u8[t.8.2{r1}, t.10.1{r2}]
        call _printStringLength@@u8@u8
        add rsp, 32
        add rsp, 40
        ret

        ; void _printIntLf@u8
        ;   rsp+48: arg number
_printIntLf@u8:
        sub rsp, 8
        sub rsp, 32
        ; cast t.1.1{r1}(i64), number{r1}(u8)
        movzx rcx, cl
        ; call _printIntLf@i64[t.1.1{r1}]
        call _printIntLf@i64
        add rsp, 32
        add rsp, 8
        ret

        ; void _printIntLf@i64
        ;   rsp+48: arg number
_printIntLf@i64:
        ; save clobbered non-volatile registers
        push rbx
        sub rsp, 32
        ; move number{r6}, number{r1}
        mov rbx, rcx
        ; branch number{r6} gteq 0: if_3_end
        cmp rbx, 0
        jge if_3_end
        ; const arg.0.0{r1}, 45
        mov cl, 45
        ; call _printChar@u8[arg.0.0{r1}]
        call _printChar@u8
        ; neg number.2{r0}, number{r6}
        mov rax, rbx
        neg rax
        ; move number.1{r6}, number.2{r0}
        mov rbx, rax
if_3_end:
        ; move number.1{r1}, number.1{r6}
        mov rcx, rbx
        ; call _printUint@i64[number.1{r1}]
        call _printUint@i64
        ; const arg.2.0{r1}, 10
        mov cl, 10
        ; call _printChar@u8[arg.2.0{r1}]
        call _printChar@u8
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop rbx
        ret

        ; void _printStringLength@@u8@u8
        ;   rsp+48: arg str
        ;   rsp+56: arg length
_printStringLength@@u8@u8:
        sub rsp, 8
        sub rsp, 32
        ; cast t.2.1{r2}(i64), length{r2}(u8)
        movzx rdx, dl
        ; call _printStringLength@@u8@i64[str{r1}, t.2.1{r2}]
        call _printStringLength@@u8@i64
        add rsp, 32
        add rsp, 8
        ret

        ; void _main
        ;   rsp+56: var t.7.1
        ;   rsp+57: var t.8.1
        ;   rsp+58: var t.9.1
        ;   rsp+32: var arg.5.4
_main:
        sub rsp, 16
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 40
        ; begin initialize global variables
        ; const t.0.1{r0}, 0
        mov al, 0
        ; addrof a.1.1{r1}, nonBlockingExtended
        lea rcx, [var_0]
        ; store [a.1.1{r1}], t.0.1{r0}
        mov [rcx], al
        ; const t.2.1{r0}, 0
        mov al, 0
        ; addrof a.3.1{r1}, nonBlockingPrefix
        lea rcx, [var_1]
        ; store [a.3.1{r1}], t.2.1{r0}
        mov [rcx], al
        ; addrof a.5.1{r1}, i
        lea rcx, [var_2]
        ; store [a.5.1{r1}], t.4.1{r0}
        mov [rcx], al
        ; end initialize global variables
        ; call t.6.1{r0} = _next[] -> u8
        call _next
        ; move t.6.1{r6}, t.6.1{r0}
        mov bl, al
        ; call t.7.1{r0} = _next[] -> u8
        call _next
        ; addrof memVarAddr{r7}, t.7.1
        lea r12, [rsp+56]
        ; store [memVarAddr{r7}], t.7.1{r0}
        mov [r12], al
        ; call t.8.1{r0} = _next[] -> u8
        call _next
        ; addrof memVarAddr{r7}, t.8.1
        lea r12, [rsp+57]
        ; store [memVarAddr{r7}], t.8.1{r0}
        mov [r12], al
        ; call t.9.1{r0} = _next[] -> u8
        call _next
        ; addrof memVarAddr{r7}, t.9.1
        lea r12, [rsp+58]
        ; store [memVarAddr{r7}], t.9.1{r0}
        mov [r12], al
        ; call t.10.1{r0} = _next[] -> u8
        call _next
        ; addrof memVarAddr{r7}, arg.5.4
        lea r12, [rsp+32]
        ; store [memVarAddr{r7}], t.10.1{r0}
        mov [r12], al
        ; move t.6.1{r1}, t.6.1{r6}
        mov cl, bl
        ; addrof memVarAddr{r7}, t.7.1
        lea r12, [rsp+56]
        ; load t.7.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; move t.7.1{r2}, t.7.1{r0}
        mov dl, al
        ; addrof memVarAddr{r7}, t.8.1
        lea r12, [rsp+57]
        ; load t.8.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; move t.8.1{r3}, t.8.1{r0}
        mov r8b, al
        ; addrof memVarAddr{r7}, t.9.1
        lea r12, [rsp+58]
        ; load t.9.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; move t.9.1{r4}, t.9.1{r0}
        mov r9b, al
        ; call _doPrint@u8@u8@u8@u8@u8[t.6.1{r1}, t.7.1{r2}, t.8.1{r3}, t.9.1{r4}, arg.5.4]
        call _doPrint@u8@u8@u8@u8@u8
        add rsp, 40
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 16
        ret

        ; u8 _next
_next:
        sub rsp, 8
        ; addrof a.1.1{r0}, i
        lea rax, [var_2]
        ; load t.2.1{r0}, [a.1.1{r0}]
        mov al, [rax]
        ; add t.0.1{r0}, 1
        add al, 1
        ; addrof a.3.1{r1}, i
        lea rcx, [var_2]
        ; store [a.3.1{r1}], t.0.1{r0}
        mov [rcx], al
        ; 11:9 return i
        ; move a.4.1{r0}, a.4.1{r1}
        mov rax, rcx
        ; load t.5.1{r0}, [a.4.1{r0}]
        mov al, [rax]
        add rsp, 8
        ret

        ; void _doPrint@u8@u8@u8@u8@u8
        ;   rsp+64: arg a
        ;   rsp+72: arg b
        ;   rsp+80: arg c
        ;   rsp+88: arg d
        ;   rsp+96: arg e
_doPrint@u8@u8@u8@u8@u8:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; addrof memVarAddr{r7}, e
        lea r12, [rsp+96]
        ; load e{r6}, [memVarAddr{r7}]
        mov bl, [r12]
        ; addrof memVarAddr{r7}, b
        lea r12, [rsp+72]
        ; store [memVarAddr{r7}], b{r2}
        mov [r12], dl
        ; addrof memVarAddr{r7}, c
        lea r12, [rsp+80]
        ; store [memVarAddr{r7}], c{r3}
        mov [r12], r8b
        ; addrof memVarAddr{r7}, d
        lea r12, [rsp+88]
        ; store [memVarAddr{r7}], d{r4}
        mov [r12], r9b
        ; call _printIntLf@u8[a{r1}]
        call _printIntLf@u8
        ; addrof memVarAddr{r7}, b
        lea r12, [rsp+72]
        ; load b{r2}, [memVarAddr{r7}]
        mov dl, [r12]
        ; move b{r1}, b{r2}
        mov cl, dl
        ; call _printIntLf@u8[b{r1}]
        call _printIntLf@u8
        ; addrof memVarAddr{r7}, c
        lea r12, [rsp+80]
        ; load c{r3}, [memVarAddr{r7}]
        mov r8b, [r12]
        ; move c{r1}, c{r3}
        mov cl, r8b
        ; call _printIntLf@u8[c{r1}]
        call _printIntLf@u8
        ; addrof memVarAddr{r7}, d
        lea r12, [rsp+88]
        ; load d{r4}, [memVarAddr{r7}]
        mov r9b, [r12]
        ; move d{r1}, d{r4}
        mov cl, r9b
        ; call _printIntLf@u8[d{r1}]
        call _printIntLf@u8
        ; move e{r1}, e{r6}
        mov cl, bl
        ; call _printIntLf@u8[e{r1}]
        call _printIntLf@u8
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; void _printStringLength@@u8@i64
_printStringLength@@u8@i64:
        mov     rdi, rsp

        mov     r8, rdx
        mov     rdx, rcx
        lea     rcx, [hStdOut]
        mov     rcx, [rcx]
        xor     r9, r9
        push    0
        sub     rsp, 20h
          call    [WriteFile]
        mov     rsp, rdi
        ret

init:
        sub rsp, 28h
          mov rcx, STD_IN_HANDLE
          call [GetStdHandle]
          ; handle in rax, 0 if invalid
          lea rcx, [hStdIn]
          mov qword [rcx], rax

          mov rcx, STD_OUT_HANDLE
          call [GetStdHandle]
          ; handle in rax, 0 if invalid
          lea rcx, [hStdOut]
          mov qword [rcx], rax

          mov rcx, STD_ERR_HANDLE
          call [GetStdHandle]
          ; handle in rax, 0 if invalid
          lea rcx, [hStdErr]
          mov qword [rcx], rax
        add rsp, 28h
        ret

section '.data' data readable writeable
        hStdIn  rb 8
        hStdOut rb 8
        hStdErr rb 8
        ; variable 0: nonBlockingExtended (bool/1)
        var_0 rb 1
        ; variable 1: nonBlockingPrefix (u8/1)
        var_1 rb 1
        ; variable 2: i (u8/1)
        var_2 rb 1

section '.idata' import data readable writeable

library kernel32,'KERNEL32.DLL',\
        msvcrt,'MSVCRT.DLL'

import kernel32,\
       ExitProcess,'ExitProcess',\
       GetStdHandle,'GetStdHandle',\
       SetConsoleCursorPosition,'SetConsoleCursorPosition',\
       Sleep,'Sleep',\
       WriteFile,'WriteFile'

import msvcrt,\
       _getch,'_getch',\
       _kbhit,'_kbhit'
