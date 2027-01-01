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

        ; void _printNibble@u8
        ;   rsp+48: arg x
_printNibble@u8:
        sub rsp, 8
        sub rsp, 32
        ; move x.1{r0}, x{r1}
        mov al, cl
        ; and x.1{r0}, 15
        and al, 15
        ; 5:2 if x > 9
        ; branch x.1{r0} lteq 9: if_2_end
        cmp al, 9
        jbe if_2_end
        ; add x.3{r0}, 7
        add al, 7
if_2_end:
        ; move x.4{r1}, x.2{r0}
        mov cl, al
        ; add x.4{r1}, 48
        add cl, 48
        ; call _printChar@u8[x.4{r1}]
        call _printChar@u8
        add rsp, 32
        add rsp, 8
        ret

        ; void _printHex2@u8
        ;   rsp+48: arg x
_printHex2@u8:
        ; save clobbered non-volatile registers
        push rbx
        sub rsp, 32
        ; move x{r6}, x{r1}
        mov bl, cl
        ; shiftright t.1.1{r1}, 4
        shr cl, 4
        ; call _printNibble@u8[t.1.1{r1}]
        call _printNibble@u8
        ; move x{r1}, x{r6}
        mov cl, bl
        ; call _printNibble@u8[x{r1}]
        call _printNibble@u8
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
        ; const t.2.1{r0}, 0
        mov al, 0
        ; addrof a.3.1{r1}, nonBlockingExtended
        lea rcx, [var_0]
        ; store [a.3.1{r1}], t.2.1{r0}
        mov [rcx], al
        ; const t.4.1{r0}, 0
        mov al, 0
        ; addrof a.5.1{r1}, nonBlockingPrefix
        lea rcx, [var_1]
        ; store [a.5.1{r1}], t.4.1{r0}
        mov [rcx], al
        ; end initialize global variables
        ; const t.6.1{r1}, [string-0]
        lea rcx, [string_0]
        ; call _printString@@u8[t.6.1{r1}]
        call _printString@@u8
        ; const i.1{r0}, 0
        mov al, 0
        ; 19:2 for i < 16
        ; move i.2{r6}, i.1{r0}
        mov bl, al
        jmp for_3
for_3_body:
        ; 20:3 if i & 7 == 0
        ; move t.7.1{r0}, i.2{r6}
        mov al, bl
        ; and t.7.1{r0}, 7
        and al, 7
        ; branch t.7.1{r0} notequals 0: if_4_end
        cmp al, 0
        jne if_4_end
        ; const arg.1.0{r1}, 32
        mov cl, 32
        ; call _printChar@u8[arg.1.0{r1}]
        call _printChar@u8
if_4_end:
        ; move i.2{r1}, i.2{r6}
        mov cl, bl
        ; call _printNibble@u8[i.2{r1}]
        call _printNibble@u8
        ; move i.7{r0}, i.2{r6}
        mov al, bl
        ; add i.7{r0}, 1
        add al, 1
        ; move i.2{r6}, i.7{r0}
        mov bl, al
for_3:
        ; branch i.2{r6} lt 16: for_3_body
        cmp bl, 16
        jb for_3_body
        ; const arg.3.0{r1}, 10
        mov cl, 10
        ; call _printChar@u8[arg.3.0{r1}]
        call _printChar@u8
        ; const i.3{r0}, 32
        mov al, 32
        ; 27:2 for i < 128
        ; move i.4{r6}, i.3{r0}
        mov bl, al
        jmp for_5
for_5_body:
        ; 28:3 if i & 15 == 0
        ; move t.8.1{r0}, i.4{r6}
        mov al, bl
        ; and t.8.1{r0}, 15
        and al, 15
        ; branch t.8.1{r0} notequals 0: if_6_end
        cmp al, 0
        jne if_6_end
        ; move i.4{r1}, i.4{r6}
        mov cl, bl
        ; call _printHex2@u8[i.4{r1}]
        call _printHex2@u8
if_6_end:
        ; 31:3 if i & 7 == 0
        ; move t.9.1{r0}, i.4{r6}
        mov al, bl
        ; and t.9.1{r0}, 7
        and al, 7
        ; branch t.9.1{r0} notequals 0: if_7_end
        cmp al, 0
        jne if_7_end
        ; const arg.5.0{r1}, 32
        mov cl, 32
        ; call _printChar@u8[arg.5.0{r1}]
        call _printChar@u8
if_7_end:
        ; move i.4{r1}, i.4{r6}
        mov cl, bl
        ; call _printChar@u8[i.4{r1}]
        call _printChar@u8
        ; 35:3 if i & 15 == 15
        ; move t.10.1{r0}, i.4{r6}
        mov al, bl
        ; and t.10.1{r0}, 15
        and al, 15
        ; branch t.10.1{r0} notequals 15: for_5_continue
        cmp al, 15
        jne for_5_continue
        ; const arg.7.0{r1}, 10
        mov cl, 10
        ; call _printChar@u8[arg.7.0{r1}]
        call _printChar@u8
for_5_continue:
        ; move i.10{r0}, i.4{r6}
        mov al, bl
        ; add i.10{r0}, 1
        add al, 1
        ; move i.4{r6}, i.10{r0}
        mov bl, al
for_5:
        ; branch i.4{r6} lt 128: for_5_body
        cmp bl, 128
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

section '.data' data readable
        string_0 db ' x', 0x00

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
