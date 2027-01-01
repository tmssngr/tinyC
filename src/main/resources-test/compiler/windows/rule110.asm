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

        ; void _printString@@u8
        ;   rsp+48: arg str
_printString@@u8:
        ; save clobbered non-volatile registers
        push rbx
        sub rsp, 32
        ; move str{r6}, str{r1}
        mov rbx, rcx
        ; call length.1{r0} = _strlen@@u8[str{r1}] -> i64
        call _strlen@@u8
        ; move str{r1}, str{r6}
        mov rcx, rbx
        ; move length.1{r2}, length.1{r0}
        mov rdx, rax
        ; call _printStringLength@@u8@i64[str{r1}, length.1{r2}]
        call _printStringLength@@u8@i64
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop rbx
        ret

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

        ; i64 _strlen@@u8
        ;   rsp+16: arg str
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
        add rcx, 1
for_1:
        ; load t.2.1{r2}, [str.1{r1}]
        mov dl, [rcx]
        ; branch t.2.1{r2} notequals 0: for_1_body
        cmp dl, 0
        jne for_1_body
        ; 76:9 return length
        add rsp, 8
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

        ; void _printBoard
_printBoard:
        ; save clobbered non-volatile registers
        push rbx
        sub rsp, 32
        ; const arg.0.0{r1}, 124
        mov cl, 124
        ; call _printChar@u8[arg.0.0{r1}]
        call _printChar@u8
        ; const i.1{r0}, 0
        mov al, 0
        ; 11:2 for i < 30
        ; move i.2{r6}, i.1{r0}
        mov bl, al
        jmp for_2
for_2_body:
        ; 12:3 if [...] == 0
        ; cast t.3.1{r0}(i64), i.2{r6}(u8)
        movzx rax, bl
        ; addrof t.2.1{r1}, board
        lea rcx, [var_2]
        ; add t.2.2{r1}, t.3.1{r0}
        add rcx, rax
        ; load t.1.1{r0}, [t.2.2{r1}]
        mov al, [rcx]
        ; branch t.1.1{r0} equals 0: if_3_then
        cmp al, 0
        je if_3_then
        ; const arg.1.0{r1}, 42
        mov cl, 42
        ; call _printChar@u8[arg.1.0{r1}]
        call _printChar@u8
        jmp for_2_continue
if_3_then:
        ; const arg.2.0{r1}, 32
        mov cl, 32
        ; call _printChar@u8[arg.2.0{r1}]
        call _printChar@u8
for_2_continue:
        ; move i.4{r0}, i.2{r6}
        mov al, bl
        ; add i.4{r0}, 1
        add al, 1
        ; move i.2{r6}, i.4{r0}
        mov bl, al
for_2:
        ; branch i.2{r6} lt 30: for_2_body
        cmp bl, 30
        jb for_2_body
        ; const t.4.1{r1}, [string-0]
        lea rcx, [string_0]
        ; call _printString@@u8[t.4.1{r1}]
        call _printString@@u8
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop rbx
        ret

        ; void _main
_main:
        ; save clobbered non-volatile registers
        push rbx
        sub rsp, 32
        ; begin initialize global variables
        ; const t.4.1{r0}, 0
        mov al, 0
        ; addrof a.5.1{r1}, nonBlockingExtended
        lea rcx, [var_0]
        ; store [a.5.1{r1}], t.4.1{r0}
        mov [rcx], al
        ; const t.6.1{r0}, 0
        mov al, 0
        ; addrof a.7.1{r1}, nonBlockingPrefix
        lea rcx, [var_1]
        ; store [a.7.1{r1}], t.6.1{r0}
        mov [rcx], al
        ; end initialize global variables
        ; 23:2 for i < 30
        jmp for_4
for_4_body:
        ; const t.8.1{r1}, 0
        mov cl, 0
        ; cast t.10.1{r2}(i64), i.2{r0}(u8)
        movzx rdx, al
        ; addrof t.9.1{r3}, board
        lea r8, [var_2]
        ; add t.9.2{r3}, t.10.1{r2}
        add r8, rdx
        ; store [t.9.2{r3}], t.8.1{r1}
        mov [r8], cl
        ; add i.5{r0}, 1
        add al, 1
for_4:
        ; branch i.2{r0} lt 30: for_4_body
        cmp al, 30
        jb for_4_body
        ; const t.11.1{r0}, 1
        mov al, 1
        ; const t.13.1{r1}, 29
        mov rcx, 29
        ; addrof t.12.1{r2}, board
        lea rdx, [var_2]
        ; add t.12.2{r2}, t.13.1{r1}
        add rdx, rcx
        ; store [t.12.2{r2}], t.11.1{r0}
        mov [rdx], al
        ; call _printBoard[]
        call _printBoard
        ; const i.3{r0}, 0
        mov al, 0
        ; 30:2 for i < 28
        ; move i.4{r6}, i.3{r0}
        mov bl, al
        jmp for_5
for_5_body:
        ; const t.17.1{r0}, 0
        mov rax, 0
        ; addrof t.16.1{r1}, board
        lea rcx, [var_2]
        ; add t.16.2{r1}, t.17.1{r0}
        add rcx, rax
        ; load t.15.1{r0}, [t.16.2{r1}]
        mov al, [rcx]
        ; shiftleft t.14.1{r0}, 1
        shl al, 1
        ; const t.20.1{r1}, 1
        mov rcx, 1
        ; addrof t.19.1{r2}, board
        lea rdx, [var_2]
        ; add t.19.2{r2}, t.20.1{r1}
        add rdx, rcx
        ; load t.18.1{r1}, [t.19.2{r2}]
        mov cl, [rdx]
        ; or pattern.1{r0}, t.18.1{r1}
        or al, cl
        ; const j.1{r1}, 1
        mov cl, 1
        ; 32:3 for j < 29
        ; move j.2{r2}, j.1{r1}
        mov dl, cl
        jmp for_6
for_6_body:
        ; shiftleft t.22.1{r0}, 1
        shl al, 1
        ; and t.21.1{r0}, 7
        and al, 7
        ; move t.26.1{r1}, j.2{r2}
        mov cl, dl
        ; add t.26.1{r1}, 1
        add cl, 1
        ; cast t.25.1{r1}(i64), t.26.1{r1}(u8)
        movzx rcx, cl
        ; addrof t.24.1{r3}, board
        lea r8, [var_2]
        ; add t.24.2{r3}, t.25.1{r1}
        add r8, rcx
        ; load t.23.1{r1}, [t.24.2{r3}]
        mov cl, [r8]
        ; or pattern.3{r0}, t.23.1{r1}
        or al, cl
        ; const t.29.1{r1}, 110
        mov cl, 110
        ; move t.28.1{r3}, t.29.1{r1}
        mov r8b, cl
        ; move pattern.3{r1}, pattern.3{r0}
        mov cl, al
        ; shiftright t.28.1{r3}, pattern.3{r1}
        shr r8b, cl
        ; move t.27.1{r1}, t.28.1{r3}
        mov cl, r8b
        ; and t.27.1{r1}, 1
        and cl, 1
        ; cast t.31.1{r3}(i64), j.2{r2}(u8)
        movzx r8, dl
        ; addrof t.30.1{r4}, board
        lea r9, [var_2]
        ; add t.30.2{r4}, t.31.1{r3}
        add r9, r8
        ; store [t.30.2{r4}], t.27.1{r1}
        mov [r9], cl
        ; move j.3{r1}, j.2{r2}
        mov cl, dl
        ; add j.3{r1}, 1
        add cl, 1
        ; move j.2{r2}, j.3{r1}
        mov dl, cl
for_6:
        ; branch j.2{r2} lt 29: for_6_body
        cmp dl, 29
        jb for_6_body
        ; call _printBoard[]
        call _printBoard
        ; move i.7{r0}, i.4{r6}
        mov al, bl
        ; add i.7{r0}, 1
        add al, 1
        ; move i.4{r6}, i.7{r0}
        mov bl, al
for_5:
        ; branch i.4{r6} lt 28: for_5_body
        cmp bl, 28
        jb for_5_body
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop rbx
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
        ; variable 2: board[] (u8*/30)
        var_2 rb 30

section '.data' data readable
        string_0 db '|', 0x0a, 0x00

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
