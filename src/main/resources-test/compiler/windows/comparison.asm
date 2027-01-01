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

        ; void _printIntLf@bool
        ;   rsp+48: arg value
_printIntLf@bool:
        sub rsp, 8
        sub rsp, 32
        ; const number.1{r0}, 0
        mov al, 0
        ; 48:2 if value
        ; branch value{r1} equals 0: if_3_end
        cmp cl, 0
        je if_3_end
        ; const number.3{r0}, 1
        mov al, 1
if_3_end:
        ; cast t.2.1{r1}(i64), number.2{r0}(u8)
        movzx rcx, al
        ; call _printIntLf@i64[t.2.1{r1}]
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
        ; branch number{r6} gteq 0: if_4_end
        cmp rbx, 0
        jge if_4_end
        ; const arg.0.0{r1}, 45
        mov cl, 45
        ; call _printChar@u8[arg.0.0{r1}]
        call _printChar@u8
        ; neg number.2{r0}, number{r6}
        mov rax, rbx
        neg rax
        ; move number.1{r6}, number.2{r0}
        mov rbx, rax
if_4_end:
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

        ; i64 _strlen@@u8
        ;   rsp+16: arg str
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
        add rcx, 1
for_5:
        ; load t.2.1{r2}, [str.1{r1}]
        mov dl, [rcx]
        ; branch t.2.1{r2} notequals 0: for_5_body
        cmp dl, 0
        jne for_5_body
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

        ; void _main
        ;   rsp+48: var b.1
        ;   rsp+50: var c.1
        ;   rsp+51: var d.1
_main:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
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
        ; const t.8.1{r1}, [string-0]
        lea rcx, [string_0]
        ; call _printString@@u8[t.8.1{r1}]
        call _printString@@u8
        ; const a.1{r6}, 1
        mov bx, 1
        ; const b.1{r0}, 2
        mov ax, 2
        ; lt t.9.1{r1}, a.1{r6}, b.1{r0}
        cmp bx, ax
        setl cl
        ; addrof memVarAddr{r7}, b.1
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], b.1{r0}
        mov [r12], ax
        ; call _printIntLf@bool[t.9.1{r1}]
        call _printIntLf@bool
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; lt t.10.1{r1}, b.1{r0}, a.1{r6}
        cmp ax, bx
        setl cl
        ; call _printIntLf@bool[t.10.1{r1}]
        call _printIntLf@bool
        ; const t.11.1{r1}, [string-1]
        lea rcx, [string_1]
        ; call _printString@@u8[t.11.1{r1}]
        call _printString@@u8
        ; const c.1{r0}, 0
        mov al, 0
        ; const d.1{r1}, 128
        mov cl, 128
        ; lt t.12.1{r2}, c.1{r0}, d.1{r1}
        cmp al, cl
        setb dl
        ; addrof memVarAddr{r7}, c.1
        lea r12, [rsp+50]
        ; store [memVarAddr{r7}], c.1{r0}
        mov [r12], al
        ; addrof memVarAddr{r7}, d.1
        lea r12, [rsp+51]
        ; store [memVarAddr{r7}], d.1{r1}
        mov [r12], cl
        ; move t.12.1{r1}, t.12.1{r2}
        mov cl, dl
        ; call _printIntLf@bool[t.12.1{r1}]
        call _printIntLf@bool
        ; addrof memVarAddr{r7}, c.1
        lea r12, [rsp+50]
        ; load c.1{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; addrof memVarAddr{r7}, d.1
        lea r12, [rsp+51]
        ; load d.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; lt t.13.1{r2}, d.1{r0}, c.1{r1}
        cmp al, cl
        setb dl
        ; move t.13.1{r1}, t.13.1{r2}
        mov cl, dl
        ; call _printIntLf@bool[t.13.1{r1}]
        call _printIntLf@bool
        ; const t.14.1{r1}, [string-2]
        lea rcx, [string_2]
        ; call _printString@@u8[t.14.1{r1}]
        call _printString@@u8
        ; addrof memVarAddr{r7}, b.1
        lea r12, [rsp+48]
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; lteq t.15.1{r1}, a.1{r6}, b.1{r0}
        cmp bx, ax
        setle cl
        ; call _printIntLf@bool[t.15.1{r1}]
        call _printIntLf@bool
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; lteq t.16.1{r1}, b.1{r0}, a.1{r6}
        cmp ax, bx
        setle cl
        ; call _printIntLf@bool[t.16.1{r1}]
        call _printIntLf@bool
        ; const t.17.1{r1}, [string-3]
        lea rcx, [string_3]
        ; call _printString@@u8[t.17.1{r1}]
        call _printString@@u8
        ; addrof memVarAddr{r7}, c.1
        lea r12, [rsp+50]
        ; load c.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; addrof memVarAddr{r7}, d.1
        lea r12, [rsp+51]
        ; load d.1{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; lteq t.18.1{r2}, c.1{r0}, d.1{r1}
        cmp al, cl
        setbe dl
        ; move t.18.1{r1}, t.18.1{r2}
        mov cl, dl
        ; call _printIntLf@bool[t.18.1{r1}]
        call _printIntLf@bool
        ; addrof memVarAddr{r7}, c.1
        lea r12, [rsp+50]
        ; load c.1{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; addrof memVarAddr{r7}, d.1
        lea r12, [rsp+51]
        ; load d.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; lteq t.19.1{r2}, d.1{r0}, c.1{r1}
        cmp al, cl
        setbe dl
        ; move t.19.1{r1}, t.19.1{r2}
        mov cl, dl
        ; call _printIntLf@bool[t.19.1{r1}]
        call _printIntLf@bool
        ; const t.20.1{r1}, [string-4]
        lea rcx, [string_4]
        ; call _printString@@u8[t.20.1{r1}]
        call _printString@@u8
        ; addrof memVarAddr{r7}, b.1
        lea r12, [rsp+48]
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; equals t.21.1{r1}, a.1{r6}, b.1{r0}
        cmp bx, ax
        sete cl
        ; call _printIntLf@bool[t.21.1{r1}]
        call _printIntLf@bool
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; equals t.22.1{r1}, b.1{r0}, a.1{r6}
        cmp ax, bx
        sete cl
        ; call _printIntLf@bool[t.22.1{r1}]
        call _printIntLf@bool
        ; const t.23.1{r1}, [string-5]
        lea rcx, [string_5]
        ; call _printString@@u8[t.23.1{r1}]
        call _printString@@u8
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; notequals t.24.1{r1}, a.1{r6}, b.1{r0}
        cmp bx, ax
        setne cl
        ; call _printIntLf@bool[t.24.1{r1}]
        call _printIntLf@bool
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; notequals t.25.1{r1}, b.1{r0}, a.1{r6}
        cmp ax, bx
        setne cl
        ; call _printIntLf@bool[t.25.1{r1}]
        call _printIntLf@bool
        ; const t.26.1{r1}, [string-6]
        lea rcx, [string_6]
        ; call _printString@@u8[t.26.1{r1}]
        call _printString@@u8
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; gteq t.27.1{r1}, a.1{r6}, b.1{r0}
        cmp bx, ax
        setge cl
        ; call _printIntLf@bool[t.27.1{r1}]
        call _printIntLf@bool
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; gteq t.28.1{r1}, b.1{r0}, a.1{r6}
        cmp ax, bx
        setge cl
        ; call _printIntLf@bool[t.28.1{r1}]
        call _printIntLf@bool
        ; const t.29.1{r1}, [string-7]
        lea rcx, [string_7]
        ; call _printString@@u8[t.29.1{r1}]
        call _printString@@u8
        ; addrof memVarAddr{r7}, c.1
        lea r12, [rsp+50]
        ; load c.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; addrof memVarAddr{r7}, d.1
        lea r12, [rsp+51]
        ; load d.1{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; gteq t.30.1{r2}, c.1{r0}, d.1{r1}
        cmp al, cl
        setae dl
        ; move t.30.1{r1}, t.30.1{r2}
        mov cl, dl
        ; call _printIntLf@bool[t.30.1{r1}]
        call _printIntLf@bool
        ; addrof memVarAddr{r7}, c.1
        lea r12, [rsp+50]
        ; load c.1{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; addrof memVarAddr{r7}, d.1
        lea r12, [rsp+51]
        ; load d.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; gteq t.31.1{r2}, d.1{r0}, c.1{r1}
        cmp al, cl
        setae dl
        ; move t.31.1{r1}, t.31.1{r2}
        mov cl, dl
        ; call _printIntLf@bool[t.31.1{r1}]
        call _printIntLf@bool
        ; const t.32.1{r1}, [string-8]
        lea rcx, [string_8]
        ; call _printString@@u8[t.32.1{r1}]
        call _printString@@u8
        ; addrof memVarAddr{r7}, b.1
        lea r12, [rsp+48]
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; gt t.33.1{r1}, a.1{r6}, b.1{r0}
        cmp bx, ax
        setg cl
        ; call _printIntLf@bool[t.33.1{r1}]
        call _printIntLf@bool
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; gt t.34.1{r1}, b.1{r0}, a.1{r6}
        cmp ax, bx
        setg cl
        ; call _printIntLf@bool[t.34.1{r1}]
        call _printIntLf@bool
        ; const t.35.1{r1}, [string-9]
        lea rcx, [string_9]
        ; call _printString@@u8[t.35.1{r1}]
        call _printString@@u8
        ; addrof memVarAddr{r7}, c.1
        lea r12, [rsp+50]
        ; load c.1{r6}, [memVarAddr{r7}]
        mov bl, [r12]
        ; addrof memVarAddr{r7}, d.1
        lea r12, [rsp+51]
        ; load d.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; gt t.36.1{r1}, c.1{r6}, d.1{r0}
        cmp bl, al
        seta cl
        ; call _printIntLf@bool[t.36.1{r1}]
        call _printIntLf@bool
        ; load d.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; gt t.37.1{r1}, d.1{r0}, c.1{r6}
        cmp al, bl
        seta cl
        ; call _printIntLf@bool[t.37.1{r1}]
        call _printIntLf@bool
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

section '.data' data readable
        string_0 db '< (signed)', 0x0a, 0x00
        string_1 db '< (unsigned)', 0x0a, 0x00
        string_2 db '<= (signed)', 0x0a, 0x00
        string_3 db '<= (unsigned)', 0x0a, 0x00
        string_4 db '==', 0x0a, 0x00
        string_5 db '!=', 0x0a, 0x00
        string_6 db '>= (signed)', 0x0a, 0x00
        string_7 db '>= (unsigned)', 0x0a, 0x00
        string_8 db '> (signed)', 0x0a, 0x00
        string_9 db '> (unsigned)', 0x0a, 0x00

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
