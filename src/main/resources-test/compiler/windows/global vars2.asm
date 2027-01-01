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

        ; u8 _next
_next:
        sub rsp, 8
        ; addrof a.1.1{r0}, global
        lea rax, [var_2]
        ; load copy.1{r0}, [a.1.1{r0}]
        mov al, [rax]
        ; move t.4.1{r1}, t.4.1{r0}
        mov cl, al
        ; add t.2.1{r1}, 1
        add cl, 1
        ; addrof a.5.1{r2}, global
        lea rdx, [var_2]
        ; store [a.5.1{r2}], t.2.1{r1}
        mov [rdx], cl
        ; 8:9 return copy
        add rsp, 8
        ret

        ; void _main
_main:
        ; save clobbered non-volatile registers
        push rbx
        sub rsp, 32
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
        ; addrof a.6.1{r1}, global
        lea rcx, [var_2]
        ; store [a.6.1{r1}], t.5.1{r0}
        mov [rcx], al
        ; end initialize global variables
        ; 12:2 while true
        jmp while_2
if_3_end:
        ; branch n.1{r6} gteq 2: while_2
        cmp bl, 2
        jae while_2
        ; const t.8.1{r1}, [string-1]
        lea rcx, [string_1]
        ; call _printString@@u8[t.8.1{r1}]
        call _printString@@u8
while_2:
        ; const t.7.1{r1}, [string-0]
        lea rcx, [string_0]
        ; call _printString@@u8[t.7.1{r1}]
        call _printString@@u8
        ; call n.1{r0} = _next[] -> u8
        call _next
        ; move n.1{r6}, n.1{r0}
        mov bl, al
        ; 15:3 if n == 3
        ; branch n.1{r6} notequals 3: if_3_end
        cmp bl, 3
        jne if_3_end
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
        ; variable 2: global (u8/1)
        var_2 rb 1

section '.data' data readable
        string_0 db 'loop', 0x0a, 0x00
        string_1 db '<2', 0x0a, 0x00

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
