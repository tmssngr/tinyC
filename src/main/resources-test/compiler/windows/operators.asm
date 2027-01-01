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

        ; bool _getTrue
_getTrue:
        sub rsp, 8
        sub rsp, 32
        ; const t.0.1{r1}, [string-0]
        lea rcx, [string_0]
        ; call _printString@@u8[t.0.1{r1}]
        call _printString@@u8
        ; const {r0}, 1
        mov al, 1
        add rsp, 32
        add rsp, 8
        ret

        ; bool _getFalse
_getFalse:
        sub rsp, 8
        sub rsp, 32
        ; const t.0.1{r1}, [string-1]
        lea rcx, [string_1]
        ; call _printString@@u8[t.0.1{r1}]
        call _printString@@u8
        ; const {r0}, 0
        mov al, 0
        add rsp, 32
        add rsp, 8
        ret

        ; void _printPass
_printPass:
        sub rsp, 8
        sub rsp, 32
        ; const t.0.1{r1}, [string-2]
        lea rcx, [string_2]
        ; call _printString@@u8[t.0.1{r1}]
        call _printString@@u8
        add rsp, 32
        add rsp, 8
        ret

        ; void _printError
_printError:
        sub rsp, 8
        sub rsp, 32
        ; const t.0.1{r1}, [string-3]
        lea rcx, [string_3]
        ; call _printString@@u8[t.0.1{r1}]
        call _printString@@u8
        add rsp, 32
        add rsp, 8
        ret

        ; void _logicNot
_logicNot:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; const t.2.1{r1}, [string-4]
        lea rcx, [string_4]
        ; call _printString@@u8[t.2.1{r1}]
        call _printString@@u8
        ; const t.1{r6}, 1
        mov bl, 1
        ; const f.1{r7}, 0
        mov r12b, 0
        ; 13:2 if !_getFalse([])
        ; call t.3.1{r0} = _getFalse[] -> bool
        call _getFalse
        ; branch t.3.1{r0} equals 0: if_6_then
        cmp al, 0
        je if_6_then
        ; call _printError[]
        call _printError
        jmp if_6_end
if_6_then:
        ; call _printPass[]
        call _printPass
if_6_end:
        ; notlog t.4.1{r1}, f.1{r7}
        or r12b, r12b
        sete cl
        ; call _printIntLf@bool[t.4.1{r1}]
        call _printIntLf@bool
        ; 15:2 if !_getTrue([])
        ; call t.5.1{r0} = _getTrue[] -> bool
        call _getTrue
        ; branch t.5.1{r0} equals 0: if_7_then
        cmp al, 0
        je if_7_then
        ; call _printPass[]
        call _printPass
        jmp if_7_end
if_7_then:
        ; call _printError[]
        call _printError
if_7_end:
        ; notlog t.6.1{r1}, t.1{r6}
        or bl, bl
        sete cl
        ; call _printIntLf@bool[t.6.1{r1}]
        call _printIntLf@bool
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; void _logicAnd
_logicAnd:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; const t.2.1{r1}, [string-5]
        lea rcx, [string_5]
        ; call _printString@@u8[t.2.1{r1}]
        call _printString@@u8
        ; const t.1{r6}, 1
        mov bl, 1
        ; const f.1{r7}, 0
        mov r12b, 0
        ; 23:2 if _getFalse([]) && _getFalse([])
        ; call t.3.1{r0} = _getFalse[] -> bool
        call _getFalse
        ; branch t.3.1{r0} equals 0: if_8_else
        cmp al, 0
        je if_8_else
        ; call t.4.1{r0} = _getFalse[] -> bool
        call _getFalse
        ; branch t.4.1{r0} equals 0: if_8_else
        cmp al, 0
        je if_8_else
        ; call _printError[]
        call _printError
        jmp if_8_end
if_8_else:
        ; call _printPass[]
        call _printPass
if_8_end:
        ; 24:15 logic and
        ; move t.5.1{r0}, f.1{r7}
        mov al, r12b
        ; branch t.5.1{r0} notequals 0: and_2nd_10
        cmp al, 0
        jne and_2nd_10
        ; move t.5.2{r1}, t.5.1{r0}
        mov cl, al
        jmp and_next_10
and_2nd_10:
        ; move t.5.3{r0}, f.1{r7}
        mov al, r12b
        ; move t.5.2{r1}, t.5.3{r0}
        mov cl, al
and_next_10:
        ; call _printIntLf@bool[t.5.2{r1}]
        call _printIntLf@bool
        ; 25:2 if _getFalse([]) && _getTrue([])
        ; call t.6.1{r0} = _getFalse[] -> bool
        call _getFalse
        ; branch t.6.1{r0} equals 0: if_11_else
        cmp al, 0
        je if_11_else
        ; call t.7.1{r0} = _getTrue[] -> bool
        call _getTrue
        ; branch t.7.1{r0} equals 0: if_11_else
        cmp al, 0
        je if_11_else
        ; call _printError[]
        call _printError
        jmp if_11_end
if_11_else:
        ; call _printPass[]
        call _printPass
if_11_end:
        ; 26:15 logic and
        ; move t.8.1{r0}, f.1{r7}
        mov al, r12b
        ; branch t.8.1{r0} notequals 0: and_2nd_13
        cmp al, 0
        jne and_2nd_13
        ; move t.8.2{r1}, t.8.1{r0}
        mov cl, al
        jmp and_next_13
and_2nd_13:
        ; move t.8.3{r0}, t.1{r6}
        mov al, bl
        ; move t.8.2{r1}, t.8.3{r0}
        mov cl, al
and_next_13:
        ; call _printIntLf@bool[t.8.2{r1}]
        call _printIntLf@bool
        ; 27:2 if _getTrue([]) && _getFalse([])
        ; call t.9.1{r0} = _getTrue[] -> bool
        call _getTrue
        ; branch t.9.1{r0} equals 0: if_14_else
        cmp al, 0
        je if_14_else
        ; call t.10.1{r0} = _getFalse[] -> bool
        call _getFalse
        ; branch t.10.1{r0} equals 0: if_14_else
        cmp al, 0
        je if_14_else
        ; call _printError[]
        call _printError
        jmp if_14_end
if_14_else:
        ; call _printPass[]
        call _printPass
if_14_end:
        ; 28:15 logic and
        ; move t.11.1{r0}, t.1{r6}
        mov al, bl
        ; branch t.11.1{r0} notequals 0: and_2nd_16
        cmp al, 0
        jne and_2nd_16
        ; move t.11.2{r1}, t.11.1{r0}
        mov cl, al
        jmp and_next_16
and_2nd_16:
        ; move t.11.3{r0}, f.1{r7}
        mov al, r12b
        ; move t.11.2{r1}, t.11.3{r0}
        mov cl, al
and_next_16:
        ; call _printIntLf@bool[t.11.2{r1}]
        call _printIntLf@bool
        ; 29:2 if _getTrue([]) && _getTrue([])
        ; call t.12.1{r0} = _getTrue[] -> bool
        call _getTrue
        ; branch t.12.1{r0} equals 0: if_17_else
        cmp al, 0
        je if_17_else
        ; call t.13.1{r0} = _getTrue[] -> bool
        call _getTrue
        ; branch t.13.1{r0} equals 0: if_17_else
        cmp al, 0
        je if_17_else
        ; call _printPass[]
        call _printPass
        jmp if_17_end
if_17_else:
        ; call _printError[]
        call _printError
if_17_end:
        ; 30:15 logic and
        ; move t.14.1{r0}, t.1{r6}
        mov al, bl
        ; branch t.14.1{r0} notequals 0: and_2nd_19
        cmp al, 0
        jne and_2nd_19
        ; move t.14.2{r1}, t.14.1{r0}
        mov cl, al
        jmp and_next_19
and_2nd_19:
        ; move t.14.3{r0}, t.1{r6}
        mov al, bl
        ; move t.14.2{r1}, t.14.3{r0}
        mov cl, al
and_next_19:
        ; call _printIntLf@bool[t.14.2{r1}]
        call _printIntLf@bool
        ; 32:2 if !_getFalse([]) && _getFalse([])
        ; call t.15.1{r0} = _getFalse[] -> bool
        call _getFalse
        ; branch t.15.1{r0} equals 0: if_20_then
        cmp al, 0
        je if_20_then
        ; call t.16.1{r0} = _getFalse[] -> bool
        call _getFalse
        ; branch t.16.1{r0} equals 0: if_20_then
        cmp al, 0
        je if_20_then
        ; call _printError[]
        call _printError
        jmp if_20_end
if_20_then:
        ; call _printPass[]
        call _printPass
if_20_end:
        ; 33:17 logic and
        ; move t.18.1{r0}, f.1{r7}
        mov al, r12b
        ; notlog t.17.1{r1}, t.18.2{r0}
        or al, al
        sete cl
        ; call _printIntLf@bool[t.17.1{r1}]
        call _printIntLf@bool
        ; 34:2 if !_getFalse([]) && _getTrue([])
        ; call t.19.1{r0} = _getFalse[] -> bool
        call _getFalse
        ; branch t.19.1{r0} equals 0: if_23_then
        cmp al, 0
        je if_23_then
        ; call t.20.1{r0} = _getTrue[] -> bool
        call _getTrue
        ; branch t.20.1{r0} equals 0: if_23_then
        cmp al, 0
        je if_23_then
        ; call _printError[]
        call _printError
        jmp if_23_end
if_23_then:
        ; call _printPass[]
        call _printPass
if_23_end:
        ; 35:17 logic and
        ; move t.22.1{r0}, f.1{r7}
        mov al, r12b
        ; branch t.22.1{r0} equals 0: and_next_25
        cmp al, 0
        je and_next_25
        ; move t.22.3{r0}, t.1{r6}
        mov al, bl
and_next_25:
        ; notlog t.21.1{r1}, t.22.2{r0}
        or al, al
        sete cl
        ; call _printIntLf@bool[t.21.1{r1}]
        call _printIntLf@bool
        ; 36:2 if !_getTrue([]) && _getFalse([])
        ; call t.23.1{r0} = _getTrue[] -> bool
        call _getTrue
        ; branch t.23.1{r0} equals 0: if_26_then
        cmp al, 0
        je if_26_then
        ; call t.24.1{r0} = _getFalse[] -> bool
        call _getFalse
        ; branch t.24.1{r0} equals 0: if_26_then
        cmp al, 0
        je if_26_then
        ; call _printError[]
        call _printError
        jmp if_26_end
if_26_then:
        ; call _printPass[]
        call _printPass
if_26_end:
        ; 37:17 logic and
        ; move t.26.1{r0}, t.1{r6}
        mov al, bl
        ; branch t.26.1{r0} equals 0: and_next_28
        cmp al, 0
        je and_next_28
        ; move t.26.3{r0}, f.1{r7}
        mov al, r12b
and_next_28:
        ; notlog t.25.1{r1}, t.26.2{r0}
        or al, al
        sete cl
        ; call _printIntLf@bool[t.25.1{r1}]
        call _printIntLf@bool
        ; 38:2 if !_getTrue([]) && _getTrue([])
        ; call t.27.1{r0} = _getTrue[] -> bool
        call _getTrue
        ; branch t.27.1{r0} equals 0: if_29_then
        cmp al, 0
        je if_29_then
        ; call t.28.1{r0} = _getTrue[] -> bool
        call _getTrue
        ; branch t.28.1{r0} equals 0: if_29_then
        cmp al, 0
        je if_29_then
        ; call _printPass[]
        call _printPass
        jmp if_29_end
if_29_then:
        ; call _printError[]
        call _printError
if_29_end:
        ; 39:17 logic and
        ; move t.30.1{r0}, t.1{r6}
        mov al, bl
        ; notlog t.29.1{r1}, t.30.2{r0}
        or al, al
        sete cl
        ; call _printIntLf@bool[t.29.1{r1}]
        call _printIntLf@bool
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; void _logicOr
_logicOr:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; const t.2.1{r1}, [string-6]
        lea rcx, [string_6]
        ; call _printString@@u8[t.2.1{r1}]
        call _printString@@u8
        ; const t.1{r6}, 1
        mov bl, 1
        ; const f.1{r7}, 0
        mov r12b, 0
        ; 46:2 if _getFalse([]) || _getFalse([])
        ; call t.3.1{r0} = _getFalse[] -> bool
        call _getFalse
        ; branch t.3.1{r0} notequals 0: if_32_then
        cmp al, 0
        jne if_32_then
        ; call t.4.1{r0} = _getFalse[] -> bool
        call _getFalse
        ; branch t.4.1{r0} notequals 0: if_32_then
        cmp al, 0
        jne if_32_then
        ; call _printPass[]
        call _printPass
        jmp if_32_end
if_32_then:
        ; call _printError[]
        call _printError
if_32_end:
        ; 47:15 logic or
        ; move t.5.1{r0}, f.1{r7}
        mov al, r12b
        ; branch t.5.1{r0} equals 0: or_2nd_34
        cmp al, 0
        je or_2nd_34
        ; move t.5.2{r1}, t.5.1{r0}
        mov cl, al
        jmp or_next_34
or_2nd_34:
        ; move t.5.3{r0}, f.1{r7}
        mov al, r12b
        ; move t.5.2{r1}, t.5.3{r0}
        mov cl, al
or_next_34:
        ; call _printIntLf@bool[t.5.2{r1}]
        call _printIntLf@bool
        ; 48:2 if _getFalse([]) || _getTrue([])
        ; call t.6.1{r0} = _getFalse[] -> bool
        call _getFalse
        ; branch t.6.1{r0} notequals 0: if_35_then
        cmp al, 0
        jne if_35_then
        ; call t.7.1{r0} = _getTrue[] -> bool
        call _getTrue
        ; branch t.7.1{r0} notequals 0: if_35_then
        cmp al, 0
        jne if_35_then
        ; call _printError[]
        call _printError
        jmp if_35_end
if_35_then:
        ; call _printPass[]
        call _printPass
if_35_end:
        ; 49:15 logic or
        ; move t.8.1{r0}, f.1{r7}
        mov al, r12b
        ; branch t.8.1{r0} equals 0: or_2nd_37
        cmp al, 0
        je or_2nd_37
        ; move t.8.2{r1}, t.8.1{r0}
        mov cl, al
        jmp or_next_37
or_2nd_37:
        ; move t.8.3{r0}, t.1{r6}
        mov al, bl
        ; move t.8.2{r1}, t.8.3{r0}
        mov cl, al
or_next_37:
        ; call _printIntLf@bool[t.8.2{r1}]
        call _printIntLf@bool
        ; 50:2 if _getTrue([]) || _getFalse([])
        ; call t.9.1{r0} = _getTrue[] -> bool
        call _getTrue
        ; branch t.9.1{r0} notequals 0: if_38_then
        cmp al, 0
        jne if_38_then
        ; call t.10.1{r0} = _getFalse[] -> bool
        call _getFalse
        ; branch t.10.1{r0} notequals 0: if_38_then
        cmp al, 0
        jne if_38_then
        ; call _printError[]
        call _printError
        jmp if_38_end
if_38_then:
        ; call _printPass[]
        call _printPass
if_38_end:
        ; 51:15 logic or
        ; move t.11.1{r0}, t.1{r6}
        mov al, bl
        ; branch t.11.1{r0} equals 0: or_2nd_40
        cmp al, 0
        je or_2nd_40
        ; move t.11.2{r1}, t.11.1{r0}
        mov cl, al
        jmp or_next_40
or_2nd_40:
        ; move t.11.3{r0}, f.1{r7}
        mov al, r12b
        ; move t.11.2{r1}, t.11.3{r0}
        mov cl, al
or_next_40:
        ; call _printIntLf@bool[t.11.2{r1}]
        call _printIntLf@bool
        ; 52:2 if _getTrue([]) || _getTrue([])
        ; call t.12.1{r0} = _getTrue[] -> bool
        call _getTrue
        ; branch t.12.1{r0} notequals 0: if_41_then
        cmp al, 0
        jne if_41_then
        ; call t.13.1{r0} = _getTrue[] -> bool
        call _getTrue
        ; branch t.13.1{r0} notequals 0: if_41_then
        cmp al, 0
        jne if_41_then
        ; call _printError[]
        call _printError
        jmp if_41_end
if_41_then:
        ; call _printPass[]
        call _printPass
if_41_end:
        ; 53:15 logic or
        ; move t.14.1{r0}, t.1{r6}
        mov al, bl
        ; branch t.14.1{r0} equals 0: or_2nd_43
        cmp al, 0
        je or_2nd_43
        ; move t.14.2{r1}, t.14.1{r0}
        mov cl, al
        jmp or_next_43
or_2nd_43:
        ; move t.14.3{r0}, t.1{r6}
        mov al, bl
        ; move t.14.2{r1}, t.14.3{r0}
        mov cl, al
or_next_43:
        ; call _printIntLf@bool[t.14.2{r1}]
        call _printIntLf@bool
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; void _main
        ;   rsp+48: var b.1
        ;   rsp+50: var c.1
        ;   rsp+52: var d.1
        ;   rsp+54: var t.1
        ;   rsp+55: var f.1
        ;   rsp+56: var b1.1
_main:
        sub rsp, 24
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; begin initialize global variables
        ; const t.9.1{r0}, 0
        mov al, 0
        ; addrof a.10.1{r1}, nonBlockingExtended
        lea rcx, [var_0]
        ; store [a.10.1{r1}], t.9.1{r0}
        mov [rcx], al
        ; const t.11.1{r0}, 0
        mov al, 0
        ; addrof a.12.1{r1}, nonBlockingPrefix
        lea rcx, [var_1]
        ; store [a.12.1{r1}], t.11.1{r0}
        mov [rcx], al
        ; end initialize global variables
        ; const t.13.1{r1}, [string-7]
        lea rcx, [string_7]
        ; call _printString@@u8[t.13.1{r1}]
        call _printString@@u8
        ; const a.1{r6}, 0
        mov bx, 0
        ; const b.1{r0}, 1
        mov ax, 1
        ; addrof memVarAddr{r7}, b.1
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], b.1{r0}
        mov [r12], ax
        ; const c.1{r0}, 2
        mov ax, 2
        ; addrof memVarAddr{r7}, c.1
        lea r12, [rsp+50]
        ; store [memVarAddr{r7}], c.1{r0}
        mov [r12], ax
        ; const d.1{r0}, 3
        mov ax, 3
        ; addrof memVarAddr{r7}, d.1
        lea r12, [rsp+52]
        ; store [memVarAddr{r7}], d.1{r0}
        mov [r12], ax
        ; const t.1{r0}, 1
        mov al, 1
        ; addrof memVarAddr{r7}, t.1
        lea r12, [rsp+54]
        ; store [memVarAddr{r7}], t.1{r0}
        mov [r12], al
        ; const f.1{r0}, 0
        mov al, 0
        ; addrof memVarAddr{r7}, f.1
        lea r12, [rsp+55]
        ; store [memVarAddr{r7}], f.1{r0}
        mov [r12], al
        ; move t.14.1{r1}, a.1{r6}
        mov cx, bx
        ; and t.14.1{r1}, a.1{r6}
        and cx, bx
        ; call _printIntLf@i16[t.14.1{r1}]
        call _printIntLf@i16
        ; move t.15.1{r1}, a.1{r6}
        mov cx, bx
        ; addrof memVarAddr{r7}, b.1
        lea r12, [rsp+48]
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; and t.15.1{r1}, b.1{r0}
        and cx, ax
        ; call _printIntLf@i16[t.15.1{r1}]
        call _printIntLf@i16
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; move t.16.1{r1}, b.1{r0}
        mov cx, ax
        ; and t.16.1{r1}, a.1{r6}
        and cx, bx
        ; call _printIntLf@i16[t.16.1{r1}]
        call _printIntLf@i16
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; move t.17.1{r1}, b.1{r0}
        mov cx, ax
        ; and t.17.1{r1}, b.1{r0}
        and cx, ax
        ; call _printIntLf@i16[t.17.1{r1}]
        call _printIntLf@i16
        ; const t.18.1{r1}, [string-8]
        lea rcx, [string_8]
        ; call _printString@@u8[t.18.1{r1}]
        call _printString@@u8
        ; move t.19.1{r1}, a.1{r6}
        mov cx, bx
        ; or t.19.1{r1}, a.1{r6}
        or cx, bx
        ; call _printIntLf@i16[t.19.1{r1}]
        call _printIntLf@i16
        ; move t.20.1{r1}, a.1{r6}
        mov cx, bx
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; or t.20.1{r1}, b.1{r0}
        or cx, ax
        ; call _printIntLf@i16[t.20.1{r1}]
        call _printIntLf@i16
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; move t.21.1{r1}, b.1{r0}
        mov cx, ax
        ; or t.21.1{r1}, a.1{r6}
        or cx, bx
        ; call _printIntLf@i16[t.21.1{r1}]
        call _printIntLf@i16
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; move t.22.1{r1}, b.1{r0}
        mov cx, ax
        ; or t.22.1{r1}, b.1{r0}
        or cx, ax
        ; call _printIntLf@i16[t.22.1{r1}]
        call _printIntLf@i16
        ; const t.23.1{r1}, [string-9]
        lea rcx, [string_9]
        ; call _printString@@u8[t.23.1{r1}]
        call _printString@@u8
        ; move t.24.1{r1}, a.1{r6}
        mov cx, bx
        ; xor t.24.1{r1}, a.1{r6}
        xor cx, bx
        ; call _printIntLf@i16[t.24.1{r1}]
        call _printIntLf@i16
        ; move t.25.1{r1}, a.1{r6}
        mov cx, bx
        ; addrof memVarAddr{r7}, c.1
        lea r12, [rsp+50]
        ; load c.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; xor t.25.1{r1}, c.1{r0}
        xor cx, ax
        ; call _printIntLf@i16[t.25.1{r1}]
        call _printIntLf@i16
        ; addrof memVarAddr{r7}, b.1
        lea r12, [rsp+48]
        ; load b.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; move t.26.1{r1}, b.1{r0}
        mov cx, ax
        ; xor t.26.1{r1}, a.1{r6}
        xor cx, bx
        ; call _printIntLf@i16[t.26.1{r1}]
        call _printIntLf@i16
        ; load b.1{r6}, [memVarAddr{r7}]
        mov bx, [r12]
        ; move t.27.1{r1}, b.1{r6}
        mov cx, bx
        ; addrof memVarAddr{r7}, c.1
        lea r12, [rsp+50]
        ; load c.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; xor t.27.1{r1}, c.1{r0}
        xor cx, ax
        ; call _printIntLf@i16[t.27.1{r1}]
        call _printIntLf@i16
        ; call _logicNot[]
        call _logicNot
        ; call _logicAnd[]
        call _logicAnd
        ; call _logicOr[]
        call _logicOr
        ; 82:2 if !_getTrue([]) && _getTrue([]) || !_getFalse([]) && _getFalse([])
        ; call t.28.1{r0} = _getTrue[] -> bool
        call _getTrue
        ; branch t.28.1{r0} equals 0: if_44_then
        cmp al, 0
        je if_44_then
        ; call t.29.1{r0} = _getTrue[] -> bool
        call _getTrue
        ; branch t.29.1{r0} equals 0: if_44_then
        cmp al, 0
        je if_44_then
        ; call t.30.1{r0} = _getFalse[] -> bool
        call _getFalse
        ; branch t.30.1{r0} equals 0: if_44_then
        cmp al, 0
        je if_44_then
        ; call t.31.1{r0} = _getFalse[] -> bool
        call _getFalse
        ; branch t.31.1{r0} equals 0: if_44_then
        cmp al, 0
        je if_44_then
        ; call _printError[]
        call _printError
        jmp if_44_end
if_44_then:
        ; call _printPass[]
        call _printPass
if_44_end:
        ; 88:23 logic or
        ; 88:17 logic and
        ; addrof memVarAddr{r7}, t.1
        lea r12, [rsp+54]
        ; load t.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; move t.33.1{r1}, t.1{r0}
        mov cl, al
        ; notlog t.32.1{r0}, t.33.2{r0}
        or al, al
        sete al
        ; branch t.32.1{r0} equals 0: or_2nd_48
        cmp al, 0
        je or_2nd_48
        ; move t.32.2{r1}, t.32.1{r0}
        mov cl, al
        jmp or_next_48
or_2nd_48:
        ; 88:30 logic and
        ; addrof memVarAddr{r7}, f.1
        lea r12, [rsp+55]
        ; load f.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; notlog t.32.3{r0}, t.34.2{r0}
        or al, al
        sete al
        ; move t.32.2{r1}, t.32.3{r0}
        mov cl, al
or_next_48:
        ; call _printIntLf@bool[t.32.2{r1}]
        call _printIntLf@bool
        ; const t.35.1{r1}, [string-10]
        lea rcx, [string_10]
        ; call _printString@@u8[t.35.1{r1}]
        call _printString@@u8
        ; const b10.1{r0}, 10
        mov al, 10
        ; const b6.1{r1}, 6
        mov cl, 6
        ; const b1.1{r2}, 1
        mov dl, 1
        ; and t.37.1{r0}, b6.1{r1}
        and al, cl
        ; move t.36.1{r1}, t.37.1{r0}
        mov cl, al
        ; or t.36.1{r1}, b1.1{r2}
        or cl, dl
        ; addrof memVarAddr{r7}, b1.1
        lea r12, [rsp+56]
        ; store [memVarAddr{r7}], b1.1{r2}
        mov [r12], dl
        ; call _printIntLf@u8[t.36.1{r1}]
        call _printIntLf@u8
        ; 95:20 logic or
        ; addrof memVarAddr{r7}, c.1
        lea r12, [rsp+50]
        ; load c.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; equals t.38.1{r1}, b.1{r6}, c.1{r0}
        cmp bx, ax
        sete cl
        ; branch t.38.1{r1} notequals 0: or_next_51
        cmp cl, 0
        jne or_next_51
        ; addrof memVarAddr{r7}, d.1
        lea r12, [rsp+52]
        ; load d.1{r1}, [memVarAddr{r7}]
        mov cx, [r12]
        ; lt t.38.3{r2}, c.1{r0}, d.1{r1}
        cmp ax, cx
        setl dl
        ; addrof memVarAddr{r7}, d.1
        lea r12, [rsp+52]
        ; move t.38.2{r1}, t.38.3{r2}
        mov cl, dl
or_next_51:
        ; call _printIntLf@bool[t.38.2{r1}]
        call _printIntLf@bool
        ; 96:20 logic and
        ; addrof memVarAddr{r7}, c.1
        lea r12, [rsp+50]
        ; load c.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; equals t.39.1{r1}, b.1{r6}, c.1{r0}
        cmp bx, ax
        sete cl
        ; branch t.39.1{r1} equals 0: and_next_52
        cmp cl, 0
        je and_next_52
        ; addrof memVarAddr{r7}, d.1
        lea r12, [rsp+52]
        ; load d.1{r1}, [memVarAddr{r7}]
        mov cx, [r12]
        ; lt t.39.3{r0}, c.1{r0}, d.1{r1}
        cmp ax, cx
        setl al
        ; move t.39.2{r1}, t.39.3{r0}
        mov cl, al
and_next_52:
        ; call _printIntLf@bool[t.39.2{r1}]
        call _printIntLf@bool
        ; const arg.29.0{r1}, -1
        mov cx, -1
        ; call _printIntLf@i16[arg.29.0{r1}]
        call _printIntLf@i16
        ; neg t.40.1{r1}, b.1{r6}
        mov rcx, rbx
        neg rcx
        ; call _printIntLf@i16[t.40.1{r1}]
        call _printIntLf@i16
        ; addrof memVarAddr{r7}, b1.1
        lea r12, [rsp+56]
        ; load b1.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; not t.41.1{r1}, b1.1{r0}
        mov rcx, rax
        not rcx
        ; call _printIntLf@u8[t.41.1{r1}]
        call _printIntLf@u8
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 24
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
        string_0 db ' true', 0x00
        string_1 db ' false', 0x00
        string_2 db ' -> pass ', 0x00
        string_3 db ' -> ERROR ', 0x00
        string_4 db 0x0a, 'Logic-!:', 0x0a, 0x00
        string_5 db 0x0a, 'Logic-&&:', 0x0a, 0x00
        string_6 db 0x0a, 'Logic-||:', 0x0a, 0x00
        string_7 db 'Bit-&:', 0x0a, 0x00
        string_8 db 0x0a, 'Bit-|:', 0x0a, 0x00
        string_9 db 0x0a, 'Bit-^:', 0x0a, 0x00
        string_10 db 0x0a, 0x0a, 'misc:', 0x0a, 0x00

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
