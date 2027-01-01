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

        ; void _printIntLf@i16
        ;   rsp+48: arg number
_printIntLf@i16:
        sub rsp, 8
        sub rsp, 32
        ; cast t.1.1{r1}(i64), number{r1}(i16)
        movsx rcx, cx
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

        ; i16 _printAndSum@i16@i16@i16@i16@i16@i16@i16@i16
        ;   rsp+64: arg a
        ;   rsp+72: arg b
        ;   rsp+80: arg c
        ;   rsp+88: arg d
        ;   rsp+96: arg e
        ;   rsp+104: arg f
        ;   rsp+112: arg g
        ;   rsp+120: arg h
_printAndSum@i16@i16@i16@i16@i16@i16@i16@i16:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; addrof memVarAddr{r7}, h
        lea r12, [rsp+120]
        ; load h{r6}, [memVarAddr{r7}]
        mov bx, [r12]
        ; move a{r0}, a{r1}
        mov ax, cx
        ; addrof memVarAddr{r7}, b
        lea r12, [rsp+72]
        ; store [memVarAddr{r7}], b{r2}
        mov [r12], dx
        ; addrof memVarAddr{r7}, c
        lea r12, [rsp+80]
        ; store [memVarAddr{r7}], c{r3}
        mov [r12], r8w
        ; addrof memVarAddr{r7}, d
        lea r12, [rsp+88]
        ; store [memVarAddr{r7}], d{r4}
        mov [r12], r9w
        ; addrof memVarAddr{r7}, a
        lea r12, [rsp+64]
        ; store [memVarAddr{r7}], a{r0}
        mov [r12], ax
        ; call _printIntLf@i16[a{r1}]
        call _printIntLf@i16
        ; addrof memVarAddr{r7}, b
        lea r12, [rsp+72]
        ; load b{r2}, [memVarAddr{r7}]
        mov dx, [r12]
        ; move b{r1}, b{r2}
        mov cx, dx
        ; call _printIntLf@i16[b{r1}]
        call _printIntLf@i16
        ; addrof memVarAddr{r7}, c
        lea r12, [rsp+80]
        ; load c{r3}, [memVarAddr{r7}]
        mov r8w, [r12]
        ; move c{r1}, c{r3}
        mov cx, r8w
        ; call _printIntLf@i16[c{r1}]
        call _printIntLf@i16
        ; addrof memVarAddr{r7}, d
        lea r12, [rsp+88]
        ; load d{r4}, [memVarAddr{r7}]
        mov r9w, [r12]
        ; move d{r1}, d{r4}
        mov cx, r9w
        ; call _printIntLf@i16[d{r1}]
        call _printIntLf@i16
        ; addrof memVarAddr{r7}, e
        lea r12, [rsp+96]
        ; load e{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; move e{r1}, e{r0}
        mov cx, ax
        ; call _printIntLf@i16[e{r1}]
        call _printIntLf@i16
        ; addrof memVarAddr{r7}, f
        lea r12, [rsp+104]
        ; load f{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; move f{r1}, f{r0}
        mov cx, ax
        ; call _printIntLf@i16[f{r1}]
        call _printIntLf@i16
        ; addrof memVarAddr{r7}, g
        lea r12, [rsp+112]
        ; load g{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; move g{r1}, g{r0}
        mov cx, ax
        ; call _printIntLf@i16[g{r1}]
        call _printIntLf@i16
        ; move h{r1}, h{r6}
        mov cx, bx
        ; call _printIntLf@i16[h{r1}]
        call _printIntLf@i16
        ; 17:35 return a + b + c + d + e + f + g + h
        ; addrof memVarAddr{r7}, a
        lea r12, [rsp+64]
        ; load a{r1}, [memVarAddr{r7}]
        mov cx, [r12]
        ; move t.14.1{r0}, a{r1}
        mov ax, cx
        ; addrof memVarAddr{r7}, b
        lea r12, [rsp+72]
        ; load b{r2}, [memVarAddr{r7}]
        mov dx, [r12]
        ; add t.14.1{r0}, b{r2}
        add ax, dx
        ; addrof memVarAddr{r7}, c
        lea r12, [rsp+80]
        ; load c{r3}, [memVarAddr{r7}]
        mov r8w, [r12]
        ; add t.13.1{r0}, c{r3}
        add ax, r8w
        ; addrof memVarAddr{r7}, d
        lea r12, [rsp+88]
        ; load d{r4}, [memVarAddr{r7}]
        mov r9w, [r12]
        ; add t.12.1{r0}, d{r4}
        add ax, r9w
        ; addrof memVarAddr{r7}, e
        lea r12, [rsp+96]
        ; load e{r1}, [memVarAddr{r7}]
        mov cx, [r12]
        ; add t.11.1{r0}, e{r1}
        add ax, cx
        ; addrof memVarAddr{r7}, f
        lea r12, [rsp+104]
        ; load f{r1}, [memVarAddr{r7}]
        mov cx, [r12]
        ; add t.10.1{r0}, f{r1}
        add ax, cx
        ; addrof memVarAddr{r7}, g
        lea r12, [rsp+112]
        ; load g{r1}, [memVarAddr{r7}]
        mov cx, [r12]
        ; add t.9.1{r0}, g{r1}
        add ax, cx
        ; add t.8.1{r0}, h{r6}
        add ax, bx
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; void _main
        ;   rsp+32: var arg.0.4
        ;   rsp+40: var arg.0.5
        ;   rsp+48: var arg.0.6
        ;   rsp+56: var arg.0.7
_main:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 64
        ; begin initialize global variables
        ; const t.1.1{r0}, 0
        mov al, 0
        ; addrof a.2.1{r1}, nonBlockingExtended
        lea rcx, [var_0]
        ; store [a.2.1{r1}], t.1.1{r0}
        mov [rcx], al
        ; const t.3.1{r0}, 0
        mov al, 0
        ; addrof a.4.1{r1}, nonBlockingPrefix
        lea rcx, [var_1]
        ; store [a.4.1{r1}], t.3.1{r0}
        mov [rcx], al
        ; end initialize global variables
        ; const argLit.0.4{r0}, 5
        mov ax, 5
        ; addrof memVarAddr{r7}, arg.0.4
        lea r12, [rsp+32]
        ; store [memVarAddr{r7}], argLit.0.4{r0}
        mov [r12], ax
        ; const argLit.0.5{r0}, 6
        mov ax, 6
        ; addrof memVarAddr{r7}, arg.0.5
        lea r12, [rsp+40]
        ; store [memVarAddr{r7}], argLit.0.5{r0}
        mov [r12], ax
        ; const argLit.0.6{r0}, 7
        mov ax, 7
        ; addrof memVarAddr{r7}, arg.0.6
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], argLit.0.6{r0}
        mov [r12], ax
        ; const argLit.0.7{r0}, 8
        mov ax, 8
        ; addrof memVarAddr{r7}, arg.0.7
        lea r12, [rsp+56]
        ; store [memVarAddr{r7}], argLit.0.7{r0}
        mov [r12], ax
        ; const arg.0.0{r1}, 1
        mov cx, 1
        ; const arg.0.1{r2}, 2
        mov dx, 2
        ; const arg.0.2{r3}, 3
        mov r8w, 3
        ; const arg.0.3{r4}, 4
        mov r9w, 4
        ; call sum.1{r0} = _printAndSum@i16@i16@i16@i16@i16@i16@i16@i16[arg.0.0{r1}, arg.0.1{r2}, arg.0.2{r3}, arg.0.3{r4}, arg.0.4, arg.0.5, arg.0.6, arg.0.7] -> i16
        call _printAndSum@i16@i16@i16@i16@i16@i16@i16@i16
        ; move sum.1{r1}, sum.1{r0}
        mov cx, ax
        ; call _printIntLf@i16[sum.1{r1}]
        call _printIntLf@i16
        add rsp, 64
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
