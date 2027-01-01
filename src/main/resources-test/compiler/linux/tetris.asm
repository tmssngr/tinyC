format ELF64 executable 3
segment executable
entry _start

_start:
        call _main
        mov rax, 60         ; sys_exit
        xor rdi, rdi        ; exit code 0
        syscall

        ; i16 _getChar
_getChar:
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        jmp while_1
if_2_end:
        ; call c.2{r0} = _____getChar[] -> i16
        call _____getChar
        ; move c.2{r8}, c.2{r0}
        mov bx, ax
        ; 39:3 if c == 27
        ; branch c.2{r8} equals 27: if_3_then
        cmp bx, 27
        je if_3_then
        ; branch c.2{r8} notequals 91: while_1
        cmp bx, 91
        jne while_1
        ; call c.3{r0} = _____getChar[] -> i16
        call _____getChar
        ; 47:3 if c == 65
        ; branch c.3{r0} equals 65: if_5_then
        cmp ax, 65
        je if_5_then
        ; branch c.3{r0} equals 66: if_6_then
        cmp ax, 66
        je if_6_then
        ; branch c.3{r0} equals 67: if_7_then
        cmp ax, 67
        je if_7_then
        ; branch c.3{r0} equals 68: if_8_then, while_1
        cmp ax, 68
        je if_8_then
while_1:
        ; call c.1{r0} = _____getChar[] -> i16
        call _____getChar
        ; 34:3 if c != 27
        ; branch c.1{r0} equals 27: if_2_end
        cmp ax, 27
        je if_2_end
        ; 35:11 return c
        jmp _getChar_ret
if_3_then:
        ; 40:11 return c
        ; move c.2{r0}, c.2{r8}
        mov ax, bx
        jmp _getChar_ret
if_5_then:
        ; const {r0}, -8120
        mov ax, -8120
        jmp _getChar_ret
if_6_then:
        ; const {r0}, -8112
        mov ax, -8112
        jmp _getChar_ret
if_7_then:
        ; const {r0}, -8115
        mov ax, -8115
        jmp _getChar_ret
if_8_then:
        ; const {r0}, -8117
        mov ax, -8117
_getChar_ret:
        ; restore clobbered non-volatile registers
        pop rbx
        pop r10
        pop r9
        ret

        ; i16 _getCharNonBlocking
_getCharNonBlocking:
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        jmp while_9
if_10_end:
        ; 68:3 if nonBlockingEscapeState == 1
        ; addrof a.1.1{r0}, nonBlockingEscapeState
        lea rax, [var_0]
        ; load t.2.1{r0}, [a.1.1{r0}]
        mov al, [rax]
        ; branch t.2.1{r0} equals 1: if_11_then
        cmp al, 1
        je if_11_then
        ; 79:3 if nonBlockingEscapeState == 2
        ; addrof a.7.1{r0}, nonBlockingEscapeState
        lea rax, [var_0]
        ; load t.8.1{r0}, [a.7.1{r0}]
        mov al, [rax]
        ; branch t.8.1{r0} notequals 2: if_14_end, if_14_then
        cmp al, 2
        jne if_14_end
        jmp if_14_then
if_11_then:
        ; const t.3.1{r0}, 0
        mov al, 0
        ; addrof a.4.1{r1}, nonBlockingEscapeState
        lea rdi, [var_0]
        ; store [a.4.1{r1}], t.3.1{r0}
        mov [rdi], al
        ; 70:4 if c == 27
        ; branch c.1{r8} notequals 27: if_12_end, if_12_then
        cmp bx, 27
        jne if_12_end
        jmp if_12_then
if_14_end:
        ; branch c.1{r8} notequals 27: if_19_end, if_19_then
        cmp bx, 27
        jne if_19_end
        jmp if_19_then
if_12_end:
        ; branch c.1{r8} equals 91: if_13_end, if_13_then
        cmp bx, 91
        je if_13_end
        jmp if_13_then
if_19_then:
        ; const t.11.1{r0}, 1
        mov al, 1
        ; addrof a.12.1{r1}, nonBlockingEscapeState
        lea rdi, [var_0]
        ; store [a.12.1{r1}], t.11.1{r0}
        mov [rdi], al
        jmp while_9
if_13_end:
        ; const t.5.1{r0}, 2
        mov al, 2
        ; addrof a.6.1{r1}, nonBlockingEscapeState
        lea rdi, [var_0]
        ; store [a.6.1{r1}], t.5.1{r0}
        mov [rdi], al
while_9:
        ; call c.1{r0} = _____getCharNonBlocking[] -> i16
        call _____getCharNonBlocking
        ; move c.1{r8}, c.1{r0}
        mov bx, ax
        ; 65:3 if c == -1
        ; branch c.1{r8} notequals -1: if_10_end
        cmp bx, -1
        jne if_10_end
        ; const {r0}, 0
        mov ax, 0
        jmp _getCharNonBlocking_ret
if_14_then:
        ; const t.9.1{r1}, 0
        mov dil, 0
        ; addrof a.10.1{r2}, nonBlockingEscapeState
        lea rsi, [var_0]
        ; store [a.10.1{r2}], t.9.1{r1}
        mov [rsi], dil
        ; 81:4 if c == 65
        ; branch c.1{r8} notequals 65: if_15_end, if_15_then
        cmp bx, 65
        jne if_15_end
        jmp if_15_then
if_12_then:
        ; 71:12 return c
        ; move c.1{r0}, c.1{r8}
        mov ax, bx
        jmp _getCharNonBlocking_ret
if_19_end:
        ; 99:10 return c
        ; move c.1{r0}, c.1{r8}
        mov ax, bx
        jmp _getCharNonBlocking_ret
if_13_then:
        ; 74:12 return c
        ; move c.1{r0}, c.1{r8}
        mov ax, bx
        jmp _getCharNonBlocking_ret
if_15_end:
        ; branch c.1{r8} notequals 66: if_16_end, if_16_then
        cmp bx, 66
        jne if_16_end
        jmp if_16_then
if_15_then:
        ; const {r0}, -8120
        mov ax, -8120
        jmp _getCharNonBlocking_ret
if_16_end:
        ; branch c.1{r8} notequals 67: if_17_end, if_17_then
        cmp bx, 67
        jne if_17_end
        jmp if_17_then
if_16_then:
        ; const {r0}, -8112
        mov ax, -8112
        jmp _getCharNonBlocking_ret
if_17_end:
        ; branch c.1{r8} notequals 68: if_18_end, if_18_then
        cmp bx, 68
        jne if_18_end
        jmp if_18_then
if_17_then:
        ; const {r0}, -8115
        mov ax, -8115
        jmp _getCharNonBlocking_ret
if_18_end:
        ; 93:11 return c
        ; move c.1{r0}, c.1{r8}
        mov ax, bx
        jmp _getCharNonBlocking_ret
if_18_then:
        ; const {r0}, -8117
        mov ax, -8117
_getCharNonBlocking_ret:
        ; restore clobbered non-volatile registers
        pop rbx
        pop r10
        pop r9
        ret

        ; void _setCursor@i16@i16
        ;   rsp+32: arg row
        ;   rsp+34: arg column
_setCursor@i16@i16:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; move row{r8}, row{r1}
        mov bx, di
        ; move column{r9}, column{r2}
        mov r12w, si
        ; const t.2.1{r1}, [string-1]
        lea rdi, [string_1]
        ; call _printString@@u8[t.2.1{r1}]
        call _printString@@u8
        ; move row{r1}, row{r8}
        mov di, bx
        ; call _printUint@i16[row{r1}]
        call _printUint@i16
        ; const arg.2.0{r1}, 59
        mov dil, 59
        ; call _printChar@u8[arg.2.0{r1}]
        call _printChar@u8
        ; move column{r1}, column{r9}
        mov di, r12w
        ; call _printUint@i16[column{r1}]
        call _printUint@i16
        ; const arg.4.0{r1}, 72
        mov dil, 72
        ; call _printChar@u8[arg.4.0{r1}]
        call _printChar@u8
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
        ret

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

        ; void _printUint@i16
        ;   rsp+0: arg number
_printUint@i16:
        sub rsp, 8
        ; cast t.1.1{r1}(i64), number{r1}(i16)
        movsx rdi, di
        ; call _printUint@i64[t.1.1{r1}]
        call _printUint@i64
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
        jmp while_20
_printUint@i64.no_critical_edge_4:
        ; move pos.2{r0}, pos.3{r2}
        mov al, sil
while_20:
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

        ; i64 _strlen@@u8
        ;   rsp+0: arg str
_strlen@@u8:
        sub rsp, 8
        ; const length.1{r0}, 0
        mov rax, 0
        ; 73:2 for *str != 0
        jmp for_22
for_22_body:
        ; add length.3{r0}, 1
        add rax, 1
        ; add str.2{r1}, 1
        add rdi, 1
for_22:
        ; load t.2.1{r2}, [str.1{r1}]
        mov sil, [rdi]
        ; branch t.2.1{r2} notequals 0: for_22_body
        cmp sil, 0
        jne for_22_body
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

        ; void _initRandom@i32
        ;   rsp+0: arg salt
_initRandom@i32:
        sub rsp, 8
        ; move t.1.1{r0}, salt{r1}
        mov eax, edi
        ; addrof a.2.1{r1}, __random__
        lea rdi, [var_1]
        ; store [a.2.1{r1}], t.1.1{r0}
        mov [rdi], eax
        add rsp, 8
        ret

        ; i32 _random
_random:
        sub rsp, 8
        ; addrof a.5.1{r0}, __random__
        lea rax, [var_1]
        ; load r.1{r0}, [a.5.1{r0}]
        mov eax, [rax]
        ; move t.6.1{r1}, r.1{r0}
        mov edi, eax
        ; and t.6.1{r1}, 524287
        and edi, 524287
        ; mul b.1{r1}, 48271
        movsxd rdi, edi
        imul  rdi, 48271
        ; shiftright t.7.1{r0}, 15
        sar eax, 15
        ; mul c.1{r0}, 48271
        movsxd rax, eax
        imul  rax, 48271
        ; move t.8.1{r2}, c.1{r0}
        mov esi, eax
        ; and t.8.1{r2}, 65535
        and esi, 65535
        ; shiftleft d.1{r2}, 15
        sal esi, 15
        ; shiftright t.10.1{r0}, 16
        sar eax, 16
        ; add t.9.1{r0}, b.1{r1}
        add eax, edi
        ; add e.1{r0}, d.1{r2}
        add eax, esi
        ; move t.12.1{r1}, e.1{r0}
        mov edi, eax
        ; and t.12.1{r1}, 2147483647
        and edi, 2147483647
        ; shiftright t.13.1{r0}, 31
        sar eax, 31
        ; add t.11.1{r1}, t.13.1{r0}
        add edi, eax
        ; addrof a.14.1{r0}, __random__
        lea rax, [var_1]
        ; store [a.14.1{r0}], t.11.1{r1}
        mov [rax], edi
        ; 16:9 return __random__
        ; move t.16.1{r0}, t.16.1{r1}
        mov eax, edi
        add rsp, 8
        ret

        ; i16 _random16
_random16:
        sub rsp, 8
        ; 20:25 return (i16) & 32767
        ; call t.2.1{r0} = _random[] -> i32
        call _random
        ; cast t.1.1{r0}(i16), t.2.1{r0}(i32)
        ; and t.0.1{r0}, 32767
        and ax, 32767
        add rsp, 8
        ret

        ; u8 _shapeCell@u8@u8@u8
        ;   rsp+0: arg piece
        ;   rsp+1: arg rotation
        ;   rsp+2: arg index
_shapeCell@u8@u8@u8:
        sub rsp, 8
        ; move t.12.1{r0}, piece{r1}
        mov al, dil
        ; shiftleft t.12.1{r0}, 2
        shl al, 2
        ; add t.11.1{r0}, index{r3}
        add al, dl
        ; cast t.10.1{r0}(i64), t.11.1{r0}(u8)
        movzx rax, al
        ; addrof a.13.1{r1}, shapeData
        lea rdi, [var_3]
        ; load t.9.1{r1}, [a.13.1{r1}]
        mov rdi, [rdi]
        ; add t.9.2{r1}, t.10.1{r0}
        add rdi, rax
        ; load t.8.1{r0}, [t.9.2{r1}]
        mov al, [rdi]
        ; sub cell.1{r0}, 1
        sub al, 1
        ; move row.1{r1}, cell.1{r0}
        mov dil, al
        ; shiftright row.1{r1}, 2
        shr dil, 2
        ; and column.1{r0}, 3
        and al, 3
        ; const turn.1{r3}, 0
        mov dl, 0
        ; 60:2 for turn < rotation
        jmp for_23
for_23_body:
        ; const t.14.1{r4}, 3
        mov cl, 3
        ; sub column.3{r4}, oldRow.1{r1}
        sub cl, dil
        ; add turn.3{r3}, 1
        add dl, 1
        ; move row.2{r1}, row.3{r0}
        mov dil, al
        ; move column.2{r0}, column.3{r4}
        mov al, cl
for_23:
        ; branch turn.2{r3} lt rotation{r2}: for_23_body
        cmp dl, sil
        jb for_23_body
        ; 65:20 return row << 2 | column
        ; shiftleft t.16.1{r1}, 2
        shl dil, 2
        ; or t.15.1{r1}, column.2{r0}
        or dil, al
        ; move t.15.1{r0}, t.15.1{r1}
        mov al, dil
        add rsp, 8
        ret

        ; i8 _lowestRow@u8@u8
        ;   rsp+32: arg piece
        ;   rsp+33: arg rotation
        ;   rsp+34: var lowest.2
        ;   rsp+35: var index.2
_lowestRow@u8@u8:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; move piece{r8}, piece{r1}
        mov bl, dil
        ; move rotation{r0}, rotation{r2}
        mov al, sil
        ; const lowest.1{r1}, 0
        mov dil, 0
        ; const index.1{r2}, 0
        mov sil, 0
        ; 70:2 for index < 4
        ; addrof memVarAddr{r9}, lowest.2
        lea r12, [rsp+34]
        ; store [memVarAddr{r9}], lowest.2{r1}
        mov [r12], dil
        ; move index.2{r4}, index.1{r2}
        mov cl, sil
        ; addrof memVarAddr{r9}, rotation
        lea r12, [rsp+33]
        ; store [memVarAddr{r9}], rotation{r0}
        mov [r12], al
        ; move index.2{r3}, index.2{r4}
        mov dl, cl
        ; addrof memVarAddr{r9}, lowest.2
        lea r12, [rsp+34]
        jmp for_24
for_24_body:
        ; addrof memVarAddr{r9}, lowest.2
        lea r12, [rsp+34]
        ; store [memVarAddr{r9}], lowest.2{r1}
        mov [r12], dil
        ; move index.2{r4}, index.2{r3}
        mov cl, dl
        ; addrof memVarAddr{r9}, rotation
        lea r12, [rsp+33]
        ; load rotation{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; move piece{r1}, piece{r8}
        mov dil, bl
        ; move rotation{r2}, rotation{r0}
        mov sil, al
        ; addrof memVarAddr{r9}, index.2
        lea r12, [rsp+35]
        ; store [memVarAddr{r9}], index.2{r4}
        mov [r12], cl
        ; call t.6.1{r0} = _shapeCell@u8@u8@u8[piece{r1}, rotation{r2}, index.2{r3}] -> u8
        call _shapeCell@u8@u8@u8
        ; shiftright t.5.1{r0}, 2
        shr al, 2
        ; cast row.1{r0}(i8), t.5.1{r0}(u8)
        ; 72:3 if row > lowest
        ; addrof memVarAddr{r9}, lowest.2
        lea r12, [rsp+34]
        ; load lowest.2{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; branch row.1{r0} gt lowest.2{r1}: for_24_continue
        cmp al, dil
        jg for_24_continue
        ; move lowest.3{r0}, lowest.2{r1}
        mov al, dil
for_24_continue:
        ; addrof memVarAddr{r9}, index.2
        lea r12, [rsp+35]
        ; load index.2{r3}, [memVarAddr{r9}]
        mov dl, [r12]
        ; move index.4{r2}, index.2{r3}
        mov sil, dl
        ; add index.4{r2}, 1
        add sil, 1
        ; move lowest.2{r1}, lowest.3{r0}
        mov dil, al
        ; move index.2{r3}, index.4{r2}
        mov dl, sil
for_24:
        ; branch index.2{r3} lt 4: for_24_body
        cmp dl, 4
        jb for_24_body
        ; 76:9 return lowest
        ; move lowest.2{r0}, lowest.2{r1}
        mov al, dil
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
        ret

        ; bool _canPlace@u8@u8@i8@i8
        ;   rsp+32: arg piece
        ;   rsp+33: arg rotation
        ;   rsp+34: arg x
        ;   rsp+35: arg y
        ;   rsp+36: var width.1
        ;   rsp+37: var height.1
        ;   rsp+38: var index.2
_canPlace@u8@u8@i8@i8:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; move piece{r8}, piece{r1}
        mov bl, dil
        ; move rotation{r0}, rotation{r2}
        mov al, sil
        ; addrof memVarAddr{r9}, x
        lea r12, [rsp+34]
        ; store [memVarAddr{r9}], x{r3}
        mov [r12], dl
        ; addrof memVarAddr{r9}, y
        lea r12, [rsp+35]
        ; store [memVarAddr{r9}], y{r4}
        mov [r12], cl
        ; const width.1{r1}, 10
        mov dil, 10
        ; addrof memVarAddr{r9}, width.1
        lea r12, [rsp+36]
        ; store [memVarAddr{r9}], width.1{r1}
        mov [r12], dil
        ; const height.1{r1}, 16
        mov dil, 16
        ; addrof memVarAddr{r9}, height.1
        lea r12, [rsp+37]
        ; store [memVarAddr{r9}], height.1{r1}
        mov [r12], dil
        ; const index.1{r1}, 0
        mov dil, 0
        ; 82:2 for index < 4
        ; move index.2{r4}, index.1{r1}
        mov cl, dil
        ; addrof memVarAddr{r9}, rotation
        lea r12, [rsp+33]
        ; store [memVarAddr{r9}], rotation{r0}
        mov [r12], al
        ; addrof memVarAddr{r9}, height.1
        lea r12, [rsp+37]
        ; load height.1{r5}, [memVarAddr{r9}]
        mov r8b, [r12]
        ; move index.2{r0}, index.2{r4}
        mov al, cl
        ; addrof memVarAddr{r9}, width.1
        lea r12, [rsp+36]
        ; load width.1{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; addrof memVarAddr{r9}, y
        lea r12, [rsp+35]
        ; load y{r4}, [memVarAddr{r9}]
        mov cl, [r12]
        jmp for_26
for_26_body:
        ; addrof memVarAddr{r9}, height.1
        lea r12, [rsp+37]
        ; store [memVarAddr{r9}], height.1{r5}
        mov [r12], r8b
        ; addrof memVarAddr{r9}, width.1
        lea r12, [rsp+36]
        ; store [memVarAddr{r9}], width.1{r1}
        mov [r12], dil
        ; addrof memVarAddr{r9}, x
        lea r12, [rsp+34]
        ; store [memVarAddr{r9}], x{r3}
        mov [r12], dl
        ; addrof memVarAddr{r9}, y
        lea r12, [rsp+35]
        ; store [memVarAddr{r9}], y{r4}
        mov [r12], cl
        ; move index.2{r4}, index.2{r0}
        mov cl, al
        ; addrof memVarAddr{r9}, rotation
        lea r12, [rsp+33]
        ; load rotation{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; move piece{r1}, piece{r8}
        mov dil, bl
        ; move rotation{r2}, rotation{r0}
        mov sil, al
        ; move index.2{r3}, index.2{r4}
        mov dl, cl
        ; addrof memVarAddr{r9}, index.2
        lea r12, [rsp+38]
        ; store [memVarAddr{r9}], index.2{r4}
        mov [r12], cl
        ; call cell.1{r0} = _shapeCell@u8@u8@u8[piece{r1}, rotation{r2}, index.2{r3}] -> u8
        call _shapeCell@u8@u8@u8
        ; move t.12.1{r1}, cell.1{r0}
        mov dil, al
        ; shiftright t.12.1{r1}, 2
        shr dil, 2
        ; cast cellRow.1{r1}(i8), t.12.1{r1}(u8)
        ; and t.13.1{r0}, 3
        and al, 3
        ; cast cellColumn.1{r0}(i8), t.13.1{r0}(u8)
        ; addrof memVarAddr{r9}, x
        lea r12, [rsp+34]
        ; load x{r3}, [memVarAddr{r9}]
        mov dl, [r12]
        ; move boardX.1{r2}, x{r3}
        mov sil, dl
        ; add boardX.1{r2}, cellColumn.1{r0}
        add sil, al
        ; addrof memVarAddr{r9}, y
        lea r12, [rsp+35]
        ; load y{r4}, [memVarAddr{r9}]
        mov cl, [r12]
        ; move boardY.1{r0}, y{r4}
        mov al, cl
        ; add boardY.1{r0}, cellRow.1{r1}
        add al, dil
        ; 89:3 if boardX < 0 || boardX >= width || boardY >= height
        ; branch boardX.1{r2} lt 0: if_27_then
        cmp sil, 0
        jl if_27_then
        ; addrof memVarAddr{r9}, width.1
        lea r12, [rsp+36]
        ; load width.1{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; branch boardX.1{r2} gteq width.1{r1}: if_27_then
        cmp sil, dil
        jge if_27_then
        ; addrof memVarAddr{r9}, height.1
        lea r12, [rsp+37]
        ; load height.1{r5}, [memVarAddr{r9}]
        mov r8b, [r12]
        ; branch boardY.1{r0} gteq height.1{r5}: if_27_then
        cmp al, r8b
        jge if_27_then
        ; branch boardY.1{r0} lt 0: for_26_continue
        cmp al, 0
        jl for_26_continue
        ; 93:4 if [...] != 0
        ; cast t.19.1{r0}(u8), boardY.1{r0}(i8)
        ; mul t.18.1{r0}, 10
        movsx rax, al
        imul  rax, 10
        ; cast t.20.1{r2}(u8), boardX.1{r2}(i8)
        ; add t.17.1{r0}, t.20.1{r2}
        add al, sil
        ; cast t.16.1{r0}(i64), t.17.1{r0}(u8)
        movzx rax, al
        ; addrof t.15.1{r2}, board
        lea rsi, [var_2]
        ; add t.15.2{r2}, t.16.1{r0}
        add rsi, rax
        ; load t.14.1{r0}, [t.15.2{r2}]
        mov al, [rsi]
        ; branch t.14.1{r0} notequals 0: if_31_then, for_26_continue
        cmp al, 0
        jne if_31_then
for_26_continue:
        ; addrof memVarAddr{r9}, index.2
        lea r12, [rsp+38]
        ; load index.2{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; add index.4{r0}, 1
        add al, 1
for_26:
        ; branch index.2{r0} lt 4: for_26_body
        cmp al, 4
        jb for_26_body
        ; const {r0}, 1
        mov al, 1
        jmp _canPlace@u8@u8@i8@i8_ret
if_31_then:
        ; const {r0}, 0
        mov al, 0
        jmp _canPlace@u8@u8@i8@i8_ret
if_27_then:
        ; const {r0}, 0
        mov al, 0
_canPlace@u8@u8@i8@i8_ret:
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
        ret

        ; bool _visibleCell@i8@i8
        ;   rsp+0: arg row
        ;   rsp+1: arg column
_visibleCell@i8@i8:
        sub rsp, 8
        ; 102:55 return row >= 0 && row < 16 && column >= 0 && column < 10
        ; 102:55 logic and
        ; 102:40 logic and
        ; 102:18 logic and
        ; gteq t.2.1{r0}, row{r1}, 0
        cmp dil, 0
        setge al
        ; branch t.2.1{r0} equals 0: and_next_34
        cmp al, 0
        je and_next_34
        ; lt t.2.3{r0}, row{r1}, 16
        cmp dil, 16
        setl al
and_next_34:
        ; branch t.2.2{r0} equals 0: and_next_33
        cmp al, 0
        je and_next_33
        ; gteq t.2.5{r0}, column{r2}, 0
        cmp sil, 0
        setge al
and_next_33:
        ; branch t.2.4{r0} equals 0: _visibleCell@i8@i8_ret
        cmp al, 0
        je _visibleCell@i8@i8_ret
        ; lt t.2.7{r0}, column{r2}, 10
        cmp sil, 10
        setl al
_visibleCell@i8@i8_ret:
        add rsp, 8
        ret

        ; i8 _dropPositionY
_dropPositionY:
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        ; addrof a.1.1{r0}, pieceY
        lea rax, [var_8]
        ; load y.1{r0}, [a.1.1{r0}]
        mov al, [rax]
        ; 107:2 while _canPlace@u8@u8@i8@i8([ExprVarAccess[varName=currentPiece, index=4, scope=global, type=u8, varIsArray=false, location=107:17], ExprVarAccess[varName=currentRotation, index=6, scope=global, type=u8, varIsArray=false, location=107:31], ExprVarAccess[varName=pieceX, index=7, scope=global, type=i8, varIsArray=false, location=107:48], ExprBinary[op=+, type=i8, left=ExprVarAccess[varName=y, index=0, scope=function, type=i8, varIsArray=false, location=107:56], right=ExprIntLiteral[value=1, type=i8, location=107:60], location=107:58]])
        ; move y.2{r8}, y.1{r0}
        mov bl, al
        jmp while_35
while_35_body:
        ; move y.3{r0}, y.2{r8}
        mov al, bl
        ; add y.3{r0}, 1
        add al, 1
        ; move y.2{r8}, y.3{r0}
        mov bl, al
while_35:
        ; addrof a.3.1{r0}, currentPiece
        lea rax, [var_4]
        ; load t.4.1{r1}, [a.3.1{r0}]
        mov dil, [rax]
        ; addrof a.5.1{r0}, currentRotation
        lea rax, [var_6]
        ; load t.6.1{r2}, [a.5.1{r0}]
        mov sil, [rax]
        ; addrof a.7.1{r0}, pieceX
        lea rax, [var_7]
        ; load t.8.1{r3}, [a.7.1{r0}]
        mov dl, [rax]
        ; move t.9.1{r4}, y.2{r8}
        mov cl, bl
        ; add t.9.1{r4}, 1
        add cl, 1
        ; call t.2.1{r0} = _canPlace@u8@u8@i8@i8[t.4.1{r1}, t.6.1{r2}, t.8.1{r3}, t.9.1{r4}] -> bool
        call _canPlace@u8@u8@i8@i8
        ; branch t.2.1{r0} notequals 0: while_35_body
        cmp al, 0
        jne while_35_body
        ; 110:9 return y
        ; move y.2{r0}, y.2{r8}
        mov al, bl
        ; restore clobbered non-volatile registers
        pop rbx
        pop r10
        pop r9
        ret

        ; void _printCell@u8
        ;   rsp+0: arg value
_printCell@u8:
        sub rsp, 8
        ; const chr.1{r0}, 32
        mov al, 32
        ; 115:2 if value != 0
        ; branch value{r1} notequals 0: if_36_then
        cmp dil, 0
        jne if_36_then
        ; move chr.2{r1}, chr.1{r0}
        mov dil, al
        jmp if_36_end
if_36_then:
        ; move chr.3{r0}, value{r1}
        mov al, dil
        ; add chr.3{r0}, 48
        add al, 48
        ; move chr.2{r1}, chr.3{r0}
        mov dil, al
if_36_end:
        ; call _printChar@u8[chr.2{r1}]
        call _printChar@u8
        add rsp, 8
        ret

        ; void _clearScreenRow@i16
        ;   rsp+24: arg row
_clearScreenRow@i16:
        sub rsp, 16
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        ; const arg.0.1{r2}, 0
        mov si, 0
        ; call _setCursor@i16@i16[row{r1}, arg.0.1{r2}]
        call _setCursor@i16@i16
        ; const column.1{r0}, 0
        mov al, 0
        ; 123:2 for column < 40
        ; move column.2{r8}, column.1{r0}
        mov bl, al
        jmp for_37
for_37_body:
        ; const arg.1.0{r1}, 32
        mov dil, 32
        ; call _printChar@u8[arg.1.0{r1}]
        call _printChar@u8
        ; move column.3{r0}, column.2{r8}
        mov al, bl
        ; add column.3{r0}, 1
        add al, 1
        ; move column.2{r8}, column.3{r0}
        mov bl, al
for_37:
        ; branch column.2{r8} lt 40: for_37_body
        cmp bl, 40
        jb for_37_body
        ; restore clobbered non-volatile registers
        pop rbx
        pop r10
        pop r9
        add rsp, 16
        ret

        ; void _drawBoard
        ;   rsp+32: var column.2
_drawBoard:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; const row.1{r0}, 0
        mov al, 0
        ; 129:2 for row < 16
        ; move row.2{r8}, row.1{r0}
        mov bl, al
        jmp for_38
for_38_body:
        ; move t.3.1{r0}, row.2{r8}
        mov al, bl
        ; add t.3.1{r0}, 3
        add al, 3
        ; cast t.2.1{r1}(i16), t.3.1{r0}(u8)
        movzx di, al
        ; const arg.0.1{r2}, 14
        mov si, 14
        ; call _setCursor@i16@i16[t.2.1{r1}, arg.0.1{r2}]
        call _setCursor@i16@i16
        ; const arg.1.0{r1}, 124
        mov dil, 124
        ; call _printChar@u8[arg.1.0{r1}]
        call _printChar@u8
        ; const column.1{r0}, 0
        mov al, 0
        ; 132:3 for column < 10
        jmp for_39
for_39_body:
        ; move t.8.1{r1}, row.2{r8}
        mov dil, bl
        ; mul t.8.1{r1}, 10
        movsx rdi, dil
        imul  rdi, 10
        ; add t.7.1{r1}, column.2{r0}
        add dil, al
        ; addrof memVarAddr{r9}, column.2
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], column.2{r0}
        mov [r12], al
        ; cast t.6.1{r0}(i64), t.7.1{r1}(u8)
        movzx rax, dil
        ; addrof t.5.1{r1}, board
        lea rdi, [var_2]
        ; add t.5.2{r1}, t.6.1{r0}
        add rdi, rax
        ; load t.4.1{r1}, [t.5.2{r1}]
        mov dil, [rdi]
        ; call _printCell@u8[t.4.1{r1}]
        call _printCell@u8
        ; load column.2{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; add column.3{r0}, 1
        add al, 1
for_39:
        ; branch column.2{r0} lt 10: for_39_body
        cmp al, 10
        jb for_39_body
        ; const arg.3.0{r1}, 124
        mov dil, 124
        ; call _printChar@u8[arg.3.0{r1}]
        call _printChar@u8
        ; move row.4{r0}, row.2{r8}
        mov al, bl
        ; add row.4{r0}, 1
        add al, 1
        ; move row.2{r8}, row.4{r0}
        mov bl, al
for_38:
        ; branch row.2{r8} lt 16: for_38_body
        cmp bl, 16
        jb for_38_body
        ; const arg.4.0{r1}, 19
        mov di, 19
        ; const arg.4.1{r2}, 14
        mov si, 14
        ; call _setCursor@i16@i16[arg.4.0{r1}, arg.4.1{r2}]
        call _setCursor@i16@i16
        ; const t.9.1{r1}, [string-2]
        lea rdi, [string_2]
        ; call _printString@@u8[t.9.1{r1}]
        call _printString@@u8
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
        ret

        ; void _drawActive
        ;   rsp+32: var row.1
        ;   rsp+33: var column.1
_drawActive:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; 142:2 if gameOver
        ; addrof a.4.1{r0}, gameOver
        lea rax, [var_13]
        ; load t.5.1{r0}, [a.4.1{r0}]
        mov al, [rax]
        ; branch t.5.1{r0} notequals 0: _drawActive_ret
        cmp al, 0
        jne _drawActive_ret
        ; const index.1{r0}, 0
        mov al, 0
        ; 145:2 for index < 4
        ; move index.2{r8}, index.1{r0}
        mov bl, al
        jmp for_41
for_41_body:
        ; addrof a.6.1{r0}, currentPiece
        lea rax, [var_4]
        ; load t.7.1{r1}, [a.6.1{r0}]
        mov dil, [rax]
        ; addrof a.8.1{r0}, currentRotation
        lea rax, [var_6]
        ; load t.9.1{r2}, [a.8.1{r0}]
        mov sil, [rax]
        ; move index.2{r3}, index.2{r8}
        mov dl, bl
        ; call cell.1{r0} = _shapeCell@u8@u8@u8[t.7.1{r1}, t.9.1{r2}, index.2{r3}] -> u8
        call _shapeCell@u8@u8@u8
        ; addrof a.10.1{r1}, pieceY
        lea rdi, [var_8]
        ; load t.11.1{r1}, [a.10.1{r1}]
        mov dil, [rdi]
        ; move t.13.1{r2}, cell.1{r0}
        mov sil, al
        ; shiftright t.13.1{r2}, 2
        shr sil, 2
        ; cast t.12.1{r2}(i8), t.13.1{r2}(u8)
        ; move row.1{r3}, t.11.1{r1}
        mov dl, dil
        ; add row.1{r3}, t.12.1{r2}
        add dl, sil
        ; addrof a.14.1{r1}, pieceX
        lea rdi, [var_7]
        ; load t.15.1{r1}, [a.14.1{r1}]
        mov dil, [rdi]
        ; and t.17.1{r0}, 3
        and al, 3
        ; cast t.16.1{r0}(i8), t.17.1{r0}(u8)
        ; move column.1{r4}, t.15.1{r1}
        mov cl, dil
        ; add column.1{r4}, t.16.1{r0}
        add cl, al
        ; 149:3 if _visibleCell@i8@i8([ExprVarAccess[varName=row, index=2, scope=function, type=i8, varIsArray=false, location=149:18], ExprVarAccess[varName=column, index=3, scope=function, type=i8, varIsArray=false, location=149:23]])
        ; move row.1{r1}, row.1{r3}
        mov dil, dl
        ; addrof memVarAddr{r9}, row.1
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], row.1{r3}
        mov [r12], dl
        ; move column.1{r2}, column.1{r4}
        mov sil, cl
        ; addrof memVarAddr{r9}, column.1
        lea r12, [rsp+33]
        ; store [memVarAddr{r9}], column.1{r4}
        mov [r12], cl
        ; call t.18.1{r0} = _visibleCell@i8@i8[row.1{r1}, column.1{r2}] -> bool
        call _visibleCell@i8@i8
        ; branch t.18.1{r0} equals 0: for_41_continue
        cmp al, 0
        je for_41_continue
        ; addrof memVarAddr{r9}, row.1
        lea r12, [rsp+32]
        ; load row.1{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; move t.20.1{r0}, row.1{r1}
        mov al, dil
        ; add t.20.1{r0}, 3
        add al, 3
        ; cast t.19.1{r1}(i16), t.20.1{r0}(i8)
        movsx di, al
        ; addrof memVarAddr{r9}, column.1
        lea r12, [rsp+33]
        ; load column.1{r2}, [memVarAddr{r9}]
        mov sil, [r12]
        ; move t.23.1{r0}, column.1{r2}
        mov al, sil
        ; add t.23.1{r0}, 14
        add al, 14
        ; add t.22.1{r0}, 1
        add al, 1
        ; cast t.21.1{r2}(i16), t.22.1{r0}(i8)
        movsx si, al
        ; call _setCursor@i16@i16[t.19.1{r1}, t.21.1{r2}]
        call _setCursor@i16@i16
        ; addrof a.25.1{r0}, currentPiece
        lea rax, [var_4]
        ; load t.26.1{r0}, [a.25.1{r0}]
        mov al, [rax]
        ; move t.24.1{r1}, t.26.1{r0}
        mov dil, al
        ; add t.24.1{r1}, 1
        add dil, 1
        ; call _printCell@u8[t.24.1{r1}]
        call _printCell@u8
for_41_continue:
        ; move index.4{r0}, index.2{r8}
        mov al, bl
        ; add index.4{r0}, 1
        add al, 1
        ; move index.2{r8}, index.4{r0}
        mov bl, al
for_41:
        ; branch index.2{r8} lt 4: for_41_body, _drawActive_ret
        cmp bl, 4
        jb for_41_body
_drawActive_ret:
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
        ret

        ; void _drawNext
_drawNext:
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        ; const arg.0.0{r1}, 2
        mov di, 2
        ; const arg.0.1{r2}, 28
        mov si, 28
        ; call _setCursor@i16@i16[arg.0.0{r1}, arg.0.1{r2}]
        call _setCursor@i16@i16
        ; const t.5.1{r1}, [string-3]
        lea rdi, [string_3]
        ; call _printString@@u8[t.5.1{r1}]
        call _printString@@u8
        ; const row.1{r0}, 0
        mov al, 0
        ; 159:2 for row < 4
        ; move row.2{r8}, row.1{r0}
        mov bl, al
        jmp for_43
for_43_body:
        ; move t.7.1{r0}, row.2{r8}
        mov al, bl
        ; add t.7.1{r0}, 3
        add al, 3
        ; cast t.6.1{r1}(i16), t.7.1{r0}(u8)
        movzx di, al
        ; const arg.2.1{r2}, 28
        mov si, 28
        ; call _setCursor@i16@i16[t.6.1{r1}, arg.2.1{r2}]
        call _setCursor@i16@i16
        ; const t.8.1{r1}, [string-4]
        lea rdi, [string_4]
        ; call _printString@@u8[t.8.1{r1}]
        call _printString@@u8
        ; move row.3{r0}, row.2{r8}
        mov al, bl
        ; add row.3{r0}, 1
        add al, 1
        ; move row.2{r8}, row.3{r0}
        mov bl, al
for_43:
        ; branch row.2{r8} lt 4: for_43_body
        cmp bl, 4
        jb for_43_body
        ; const index.1{r0}, 0
        mov al, 0
        ; 163:2 for index < 4
        ; move index.2{r8}, index.1{r0}
        mov bl, al
        jmp for_44
for_44_body:
        ; addrof a.9.1{r0}, nextPiece
        lea rax, [var_5]
        ; load t.10.1{r1}, [a.9.1{r0}]
        mov dil, [rax]
        ; move index.2{r3}, index.2{r8}
        mov dl, bl
        ; const arg.4.1{r2}, 0
        mov sil, 0
        ; call cell.1{r0} = _shapeCell@u8@u8@u8[t.10.1{r1}, arg.4.1{r2}, index.2{r3}] -> u8
        call _shapeCell@u8@u8@u8
        ; move t.12.1{r1}, cell.1{r0}
        mov dil, al
        ; shiftright t.12.1{r1}, 2
        shr dil, 2
        ; cast t.11.1{r1}(i8), t.12.1{r1}(u8)
        ; add row.4{r1}, 3
        add dil, 3
        ; and t.14.1{r0}, 3
        and al, 3
        ; cast t.13.1{r0}(i8), t.14.1{r0}(u8)
        ; add column.1{r0}, 28
        add al, 28
        ; cast t.15.1{r1}(i16), row.4{r1}(i8)
        movsx di, dil
        ; cast t.16.1{r2}(i16), column.1{r0}(i8)
        movsx si, al
        ; call _setCursor@i16@i16[t.15.1{r1}, t.16.1{r2}]
        call _setCursor@i16@i16
        ; addrof a.18.1{r0}, nextPiece
        lea rax, [var_5]
        ; load t.19.1{r0}, [a.18.1{r0}]
        mov al, [rax]
        ; move t.17.1{r1}, t.19.1{r0}
        mov dil, al
        ; add t.17.1{r1}, 1
        add dil, 1
        ; call _printCell@u8[t.17.1{r1}]
        call _printCell@u8
        ; move index.3{r0}, index.2{r8}
        mov al, bl
        ; add index.3{r0}, 1
        add al, 1
        ; move index.2{r8}, index.3{r0}
        mov bl, al
for_44:
        ; branch index.2{r8} lt 4: for_44_body
        cmp bl, 4
        jb for_44_body
        ; restore clobbered non-volatile registers
        pop rbx
        pop r10
        pop r9
        ret

        ; u8 _decimalDigits@i16
        ;   rsp+0: arg value
_decimalDigits@i16:
        sub rsp, 8
        ; const digits.1{r0}, 1
        mov al, 1
        ; 174:2 while value >= 10
        ; move digits.2{r2}, digits.1{r0}
        mov sil, al
        jmp while_45
while_45_body:
        ; move value.2{r0}, value.2{r1}
        mov ax, di
        ; div value.2{r0}, 10
        movsx rax, ax
        cqo
        mov rcx, 10
        idiv rcx
        ; move value.2{r1}, value.2{r0}
        mov di, ax
        ; move digits.3{r0}, digits.2{r2}
        mov al, sil
        ; add digits.3{r0}, 1
        add al, 1
        ; move digits.2{r2}, digits.3{r0}
        mov sil, al
while_45:
        ; branch value.1{r1} gteq 10: while_45_body
        cmp di, 10
        jge while_45_body
        ; 178:9 return digits
        ; move digits.2{r0}, digits.2{r2}
        mov al, sil
        add rsp, 8
        ret

        ; void _redraw
_redraw:
        sub rsp, 8
        ; call _drawBoard[]
        call _drawBoard
        ; call _drawActive[]
        call _drawActive
        add rsp, 8
        ret

        ; void _rememberDrawnActive
_rememberDrawnActive:
        sub rsp, 8
        ; addrof a.1.1{r0}, pieceX
        lea rax, [var_7]
        ; load t.0.1{r0}, [a.1.1{r0}]
        mov al, [rax]
        ; addrof a.2.1{r1}, drawnX
        lea rdi, [var_15]
        ; store [a.2.1{r1}], t.0.1{r0}
        mov [rdi], al
        ; addrof a.4.1{r0}, pieceY
        lea rax, [var_8]
        ; load t.3.1{r0}, [a.4.1{r0}]
        mov al, [rax]
        ; addrof a.5.1{r1}, drawnY
        lea rdi, [var_16]
        ; store [a.5.1{r1}], t.3.1{r0}
        mov [rdi], al
        ; addrof a.7.1{r0}, currentRotation
        lea rax, [var_6]
        ; load t.6.1{r0}, [a.7.1{r0}]
        mov al, [rax]
        ; addrof a.8.1{r1}, drawnRotation
        lea rdi, [var_17]
        ; store [a.8.1{r1}], t.6.1{r0}
        mov [rdi], al
        ; addrof a.10.1{r0}, currentPiece
        lea rax, [var_4]
        ; load t.9.1{r0}, [a.10.1{r0}]
        mov al, [rax]
        ; addrof a.11.1{r1}, drawnPiece
        lea rdi, [var_18]
        ; store [a.11.1{r1}], t.9.1{r0}
        mov [rdi], al
        ; const t.12.1{r0}, 1
        mov al, 1
        ; addrof a.13.1{r1}, drawnValid
        lea rdi, [var_19]
        ; store [a.13.1{r1}], t.12.1{r0}
        mov [rdi], al
        add rsp, 8
        ret

        ; void _redrawActive
        ;   rsp+32: var row.1
        ;   rsp+33: var column.1
_redrawActive:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; 195:2 if !drawnValid || boardDirty
        ; addrof a.4.1{r0}, drawnValid
        lea rax, [var_19]
        ; load t.5.1{r0}, [a.4.1{r0}]
        mov al, [rax]
        ; branch t.5.1{r0} equals 0: if_46_then
        cmp al, 0
        je if_46_then
        ; addrof a.6.1{r0}, boardDirty
        lea rax, [var_20]
        ; load t.7.1{r0}, [a.6.1{r0}]
        mov al, [rax]
        ; branch t.7.1{r0} notequals 0: if_46_then
        cmp al, 0
        jne if_46_then
        ; const index.1{r0}, 0
        mov al, 0
        ; 201:3 for index < 4
        ; move index.2{r8}, index.1{r0}
        mov bl, al
        jmp for_48
for_48_body:
        ; addrof a.10.1{r0}, drawnPiece
        lea rax, [var_18]
        ; load t.11.1{r1}, [a.10.1{r0}]
        mov dil, [rax]
        ; addrof a.12.1{r0}, drawnRotation
        lea rax, [var_17]
        ; load t.13.1{r2}, [a.12.1{r0}]
        mov sil, [rax]
        ; move index.2{r3}, index.2{r8}
        mov dl, bl
        ; call cell.1{r0} = _shapeCell@u8@u8@u8[t.11.1{r1}, t.13.1{r2}, index.2{r3}] -> u8
        call _shapeCell@u8@u8@u8
        ; addrof a.14.1{r1}, drawnY
        lea rdi, [var_16]
        ; load t.15.1{r1}, [a.14.1{r1}]
        mov dil, [rdi]
        ; move t.17.1{r2}, cell.1{r0}
        mov sil, al
        ; shiftright t.17.1{r2}, 2
        shr sil, 2
        ; cast t.16.1{r2}(i8), t.17.1{r2}(u8)
        ; move row.1{r3}, t.15.1{r1}
        mov dl, dil
        ; add row.1{r3}, t.16.1{r2}
        add dl, sil
        ; addrof a.18.1{r1}, drawnX
        lea rdi, [var_15]
        ; load t.19.1{r1}, [a.18.1{r1}]
        mov dil, [rdi]
        ; and t.21.1{r0}, 3
        and al, 3
        ; cast t.20.1{r0}(i8), t.21.1{r0}(u8)
        ; move column.1{r4}, t.19.1{r1}
        mov cl, dil
        ; add column.1{r4}, t.20.1{r0}
        add cl, al
        ; 205:4 if _visibleCell@i8@i8([ExprVarAccess[varName=row, index=2, scope=function, type=i8, varIsArray=false, location=205:19], ExprVarAccess[varName=column, index=3, scope=function, type=i8, varIsArray=false, location=205:24]])
        ; move row.1{r1}, row.1{r3}
        mov dil, dl
        ; addrof memVarAddr{r9}, row.1
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], row.1{r3}
        mov [r12], dl
        ; move column.1{r2}, column.1{r4}
        mov sil, cl
        ; addrof memVarAddr{r9}, column.1
        lea r12, [rsp+33]
        ; store [memVarAddr{r9}], column.1{r4}
        mov [r12], cl
        ; call t.22.1{r0} = _visibleCell@i8@i8[row.1{r1}, column.1{r2}] -> bool
        call _visibleCell@i8@i8
        ; branch t.22.1{r0} equals 0: for_48_continue
        cmp al, 0
        je for_48_continue
        ; addrof memVarAddr{r9}, row.1
        lea r12, [rsp+32]
        ; load row.1{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; move t.24.1{r0}, row.1{r1}
        mov al, dil
        ; add t.24.1{r0}, 3
        add al, 3
        ; cast t.23.1{r1}(i16), t.24.1{r0}(i8)
        movsx di, al
        ; addrof memVarAddr{r9}, column.1
        lea r12, [rsp+33]
        ; load column.1{r2}, [memVarAddr{r9}]
        mov sil, [r12]
        ; move t.27.1{r0}, column.1{r2}
        mov al, sil
        ; add t.27.1{r0}, 14
        add al, 14
        ; add t.26.1{r0}, 1
        add al, 1
        ; cast t.25.1{r2}(i16), t.26.1{r0}(i8)
        movsx si, al
        ; call _setCursor@i16@i16[t.23.1{r1}, t.25.1{r2}]
        call _setCursor@i16@i16
        ; addrof memVarAddr{r9}, row.1
        lea r12, [rsp+32]
        ; load row.1{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; cast t.33.1{r0}(u8), row.1{r1}(i8)
        mov al, dil
        ; mul t.32.1{r0}, 10
        movsx rax, al
        imul  rax, 10
        ; addrof memVarAddr{r9}, column.1
        lea r12, [rsp+33]
        ; load column.1{r2}, [memVarAddr{r9}]
        mov sil, [r12]
        ; cast t.34.1{r1}(u8), column.1{r2}(i8)
        mov dil, sil
        ; add t.31.1{r0}, t.34.1{r1}
        add al, dil
        ; cast t.30.1{r0}(i64), t.31.1{r0}(u8)
        movzx rax, al
        ; addrof t.29.1{r1}, board
        lea rdi, [var_2]
        ; add t.29.2{r1}, t.30.1{r0}
        add rdi, rax
        ; load t.28.1{r1}, [t.29.2{r1}]
        mov dil, [rdi]
        ; call _printCell@u8[t.28.1{r1}]
        call _printCell@u8
for_48_continue:
        ; move index.4{r0}, index.2{r8}
        mov al, bl
        ; add index.4{r0}, 1
        add al, 1
        ; move index.2{r8}, index.4{r0}
        mov bl, al
for_48:
        ; branch index.2{r8} lt 4: for_48_body
        cmp bl, 4
        jb for_48_body
        ; call _drawActive[]
        call _drawActive
        jmp if_46_end
if_46_then:
        ; call _redraw[]
        call _redraw
        ; const t.8.1{r0}, 0
        mov al, 0
        ; addrof a.9.1{r1}, boardDirty
        lea rdi, [var_20]
        ; store [a.9.1{r1}], t.8.1{r0}
        mov [rdi], al
if_46_end:
        ; call _rememberDrawnActive[]
        call _rememberDrawnActive
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
        ret

        ; void _drawRightAligned@i16@@u8@u8@i16
        ;   rsp+32: arg row
        ;   rsp+40: arg label
        ;   rsp+48: arg labelLength
        ;   rsp+50: arg value
_drawRightAligned@i16@@u8@u8@i16:
        sub rsp, 24
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; move row{r8}, row{r1}
        mov bx, di
        ; addrof memVarAddr{r9}, label
        lea r12, [rsp+40]
        ; store [memVarAddr{r9}], label{r2}
        mov [r12], rsi
        ; addrof memVarAddr{r9}, labelLength
        lea r12, [rsp+48]
        ; store [memVarAddr{r9}], labelLength{r3}
        mov [r12], dl
        ; move value{r1}, value{r4}
        mov di, cx
        ; addrof memVarAddr{r9}, value
        lea r12, [rsp+50]
        ; store [memVarAddr{r9}], value{r4}
        mov [r12], cx
        ; call t.5.1{r0} = _decimalDigits@i16[value{r1}] -> u8
        call _decimalDigits@i16
        ; addrof memVarAddr{r9}, labelLength
        lea r12, [rsp+48]
        ; load labelLength{r3}, [memVarAddr{r9}]
        mov dl, [r12]
        ; move length.1{r1}, labelLength{r3}
        mov dil, dl
        ; add length.1{r1}, t.5.1{r0}
        add dil, al
        ; const t.8.1{r0}, 40
        mov al, 40
        ; sub t.7.1{r0}, length.1{r1}
        sub al, dil
        ; cast t.6.1{r2}(i16), t.7.1{r0}(u8)
        movzx si, al
        ; move row{r1}, row{r8}
        mov di, bx
        ; call _setCursor@i16@i16[row{r1}, t.6.1{r2}]
        call _setCursor@i16@i16
        ; addrof memVarAddr{r9}, label
        lea r12, [rsp+40]
        ; load label{r2}, [memVarAddr{r9}]
        mov rsi, [r12]
        ; move label{r1}, label{r2}
        mov rdi, rsi
        ; call _printString@@u8[label{r1}]
        call _printString@@u8
        ; addrof memVarAddr{r9}, value
        lea r12, [rsp+50]
        ; load value{r4}, [memVarAddr{r9}]
        mov cx, [r12]
        ; move value{r1}, value{r4}
        mov di, cx
        ; call _printUint@i16[value{r1}]
        call _printUint@i16
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 24
        ret

        ; void _drawScore
        ;   rsp+32: var column.2
_drawScore:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; const arg.0.0{r1}, 0
        mov di, 0
        ; const arg.0.1{r2}, 14
        mov si, 14
        ; call _setCursor@i16@i16[arg.0.0{r1}, arg.0.1{r2}]
        call _setCursor@i16@i16
        ; const t.2.1{r1}, [string-5]
        lea rdi, [string_5]
        ; call _printString@@u8[t.2.1{r1}]
        call _printString@@u8
        ; const row.1{r0}, 0
        mov al, 0
        ; 225:2 for row < 2
        ; move row.2{r8}, row.1{r0}
        mov bl, al
        jmp for_50
for_50_body:
        ; const column.1{r0}, 20
        mov al, 20
        ; 226:3 for column < 40
        jmp for_51
for_51_body:
        ; cast t.3.1{r1}(i16), row.2{r8}(u8)
        movzx di, bl
        ; cast t.4.1{r2}(i16), column.2{r0}(u8)
        movzx si, al
        ; addrof memVarAddr{r9}, column.2
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], column.2{r0}
        mov [r12], al
        ; call _setCursor@i16@i16[t.3.1{r1}, t.4.1{r2}]
        call _setCursor@i16@i16
        ; const arg.3.0{r1}, 32
        mov dil, 32
        ; call _printChar@u8[arg.3.0{r1}]
        call _printChar@u8
        ; load column.2{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; add column.3{r0}, 1
        add al, 1
for_51:
        ; branch column.2{r0} lt 40: for_51_body
        cmp al, 40
        jb for_51_body
        ; move row.4{r0}, row.2{r8}
        mov al, bl
        ; add row.4{r0}, 1
        add al, 1
        ; move row.2{r8}, row.4{r0}
        mov bl, al
for_50:
        ; branch row.2{r8} lt 2: for_50_body
        cmp bl, 2
        jb for_50_body
        ; const t.5.1{r2}, [string-6]
        lea rsi, [string_6]
        ; addrof a.6.1{r0}, score
        lea rax, [var_9]
        ; load t.7.1{r4}, [a.6.1{r0}]
        mov cx, [rax]
        ; const arg.4.0{r1}, 0
        mov di, 0
        ; const arg.4.2{r3}, 7
        mov dl, 7
        ; call _drawRightAligned@i16@@u8@u8@i16[arg.4.0{r1}, t.5.1{r2}, arg.4.2{r3}, t.7.1{r4}]
        call _drawRightAligned@i16@@u8@u8@i16
        ; const t.8.1{r2}, [string-7]
        lea rsi, [string_7]
        ; addrof a.9.1{r0}, highscore
        lea rax, [var_10]
        ; load t.10.1{r4}, [a.9.1{r0}]
        mov cx, [rax]
        ; const arg.5.0{r1}, 1
        mov di, 1
        ; const arg.5.2{r3}, 11
        mov dl, 11
        ; call _drawRightAligned@i16@@u8@u8@i16[arg.5.0{r1}, t.8.1{r2}, arg.5.2{r3}, t.10.1{r4}]
        call _drawRightAligned@i16@@u8@u8@i16
        ; const t.11.1{r0}, 0
        mov al, 0
        ; addrof a.12.1{r1}, scoreDirty
        lea rdi, [var_21]
        ; store [a.12.1{r1}], t.11.1{r0}
        mov [rdi], al
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
        ret

        ; void _drawStatus
_drawStatus:
        sub rsp, 8
        ; const arg.0.0{r1}, 20
        mov di, 20
        ; call _clearScreenRow@i16[arg.0.0{r1}]
        call _clearScreenRow@i16
        ; const arg.1.0{r1}, 20
        mov di, 20
        ; const arg.1.1{r2}, 0
        mov si, 0
        ; call _setCursor@i16@i16[arg.1.0{r1}, arg.1.1{r2}]
        call _setCursor@i16@i16
        ; 239:2 if gameOver
        ; addrof a.0.1{r0}, gameOver
        lea rax, [var_13]
        ; load t.1.1{r0}, [a.0.1{r0}]
        mov al, [rax]
        ; branch t.1.1{r0} notequals 0: if_52_then
        cmp al, 0
        jne if_52_then
        ; 242:7 if paused
        ; addrof a.3.1{r0}, paused
        lea rax, [var_14]
        ; load t.4.1{r0}, [a.3.1{r0}]
        mov al, [rax]
        ; branch t.4.1{r0} equals 0: if_53_else, if_53_then
        cmp al, 0
        je if_53_else
        jmp if_53_then
if_52_then:
        ; const t.2.1{r1}, [string-8]
        lea rdi, [string_8]
        ; call _printString@@u8[t.2.1{r1}]
        call _printString@@u8
        jmp if_52_end
if_53_else:
        ; const t.6.1{r1}, [string-10]
        lea rdi, [string_10]
        ; call _printString@@u8[t.6.1{r1}]
        call _printString@@u8
        ; addrof a.7.1{r0}, level
        lea rax, [var_11]
        ; load t.8.1{r1}, [a.7.1{r0}]
        mov di, [rax]
        ; call _printUint@i16[t.8.1{r1}]
        call _printUint@i16
        jmp if_52_end
if_53_then:
        ; const t.5.1{r1}, [string-9]
        lea rdi, [string_9]
        ; call _printString@@u8[t.5.1{r1}]
        call _printString@@u8
if_52_end:
        ; const t.9.1{r0}, 0
        mov al, 0
        ; addrof a.10.1{r1}, statusDirty
        lea rdi, [var_22]
        ; store [a.10.1{r1}], t.9.1{r0}
        mov [rdi], al
        add rsp, 8
        ret

        ; u8 _clearLines
_clearLines:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        ; const cleared.1{r0}, 0
        mov al, 0
        ; const width.1{r1}, 10
        mov dil, 10
        ; const row.1{r2}, 15
        mov sil, 15
        ; 256:2 while row >= 0
        jmp while_54
while_54_body:
        ; const full.1{r3}, 1
        mov dl, 1
        ; const column.1{r4}, 0
        mov cl, 0
        ; 258:3 for column < width
        jmp for_55
for_55_body:
        ; 259:4 if [...] == 0
        ; cast t.13.1{r5}(u8), row.2{r2}(i8)
        mov r8b, sil
        ; mul t.12.1{r5}, 10
        movsx r8, r8b
        imul  r8, 10
        ; cast t.14.1{r6}(u8), column.2{r4}(i8)
        mov r9b, cl
        ; add t.11.1{r5}, t.14.1{r6}
        add r8b, r9b
        ; cast t.10.1{r5}(i64), t.11.1{r5}(u8)
        movzx r8, r8b
        ; addrof t.9.1{r6}, board
        lea r9, [var_2]
        ; add t.9.2{r6}, t.10.1{r5}
        add r9, r8
        ; load t.8.1{r5}, [t.9.2{r6}]
        mov r8b, [r9]
        ; branch t.8.1{r5} equals 0: if_56_then
        cmp r8b, 0
        je if_56_then
        ; add column.3{r4}, 1
        add cl, 1
for_55:
        ; branch column.2{r4} gteq width.1{r1}: for_55_break, for_55_body
        cmp cl, dil
        jge for_55_break
        jmp for_55_body
if_56_then:
        ; const full.4{r3}, 0
        mov dl, 0
for_55_break:
        ; branch full.3{r3} equals 0: if_57_end
        cmp dl, 0
        je if_57_end
        ; move target.1{r3}, row.2{r2}
        mov dl, sil
        ; 266:4 while target > 0
        jmp while_58
while_58_body:
        ; const column.6{r4}, 0
        mov cl, 0
        ; 267:5 for column < width
        jmp for_59
for_59_body:
        ; move t.21.1{r5}, target.2{r3}
        mov r8b, dl
        ; sub t.21.1{r5}, 1
        sub r8b, 1
        ; cast t.20.1{r5}(u8), t.21.1{r5}(i8)
        ; mul t.19.1{r5}, 10
        movsx r8, r8b
        imul  r8, 10
        ; cast t.22.1{r6}(u8), column.7{r4}(i8)
        mov r9b, cl
        ; add t.18.1{r5}, t.22.1{r6}
        add r8b, r9b
        ; cast t.17.1{r5}(i64), t.18.1{r5}(u8)
        movzx r8, r8b
        ; addrof t.16.1{r6}, board
        lea r9, [var_2]
        ; add t.16.2{r6}, t.17.1{r5}
        add r9, r8
        ; load t.15.1{r5}, [t.16.2{r6}]
        mov r8b, [r9]
        ; cast t.27.1{r6}(u8), target.2{r3}(i8)
        mov r9b, dl
        ; mul t.26.1{r6}, 10
        movsx r9, r9b
        imul  r9, 10
        ; cast t.28.1{r7}(u8), column.7{r4}(i8)
        mov r10b, cl
        ; add t.25.1{r6}, t.28.1{r7}
        add r9b, r10b
        ; cast t.24.1{r6}(i64), t.25.1{r6}(u8)
        movzx r9, r9b
        ; addrof t.23.1{r7}, board
        lea r10, [var_2]
        ; add t.23.2{r7}, t.24.1{r6}
        add r10, r9
        ; store [t.23.2{r7}], t.15.1{r5}
        mov [r10], r8b
        ; add column.9{r4}, 1
        add cl, 1
for_59:
        ; branch column.7{r4} lt width.1{r1}: for_59_body
        cmp cl, dil
        jl for_59_body
        ; sub target.4{r3}, 1
        sub dl, 1
while_58:
        ; branch target.2{r3} gt 0: while_58_body
        cmp dl, 0
        jg while_58_body
        ; const column.4{r3}, 0
        mov dl, 0
        ; 272:4 for column < width
        jmp for_60
for_60_body:
        ; const t.29.1{r4}, 0
        mov cl, 0
        ; cast t.32.1{r5}(u8), column.5{r3}(i8)
        mov r8b, dl
        ; cast t.31.1{r5}(i64), t.32.1{r5}(u8)
        movzx r8, r8b
        ; addrof t.30.1{r6}, board
        lea r9, [var_2]
        ; add t.30.2{r6}, t.31.1{r5}
        add r9, r8
        ; store [t.30.2{r6}], t.29.1{r4}
        mov [r9], cl
        ; add column.8{r3}, 1
        add dl, 1
for_60:
        ; branch column.5{r3} lt width.1{r1}: for_60_body
        cmp dl, dil
        jl for_60_body
        ; add cleared.9{r0}, 1
        add al, 1
        ; add row.10{r2}, 1
        add sil, 1
if_57_end:
        ; sub row.7{r2}, 1
        sub sil, 1
while_54:
        ; branch row.2{r2} gteq 0: while_54_body
        cmp sil, 0
        jge while_54_body
        ; 281:9 return cleared
        ; restore clobbered non-volatile registers
        pop r10
        pop r9
        add rsp, 8
        ret

        ; u8 _randomPiece
_randomPiece:
        sub rsp, 8
        ; 285:48 return (u8)
        ; call t.2.1{r0} = _random16[] -> i16
        call _random16
        ; mod t.1.1{r3}, t.1.1{r0}, 7
        movsx rax, ax
        cqo
        mov rcx, 7
        idiv rcx
        ; move t.1.1{r1}, t.1.1{r3}
        mov di, dx
        ; cast t.0.1{r0}(u8), t.1.1{r1}(i16)
        mov al, dil
        add rsp, 8
        ret

        ; void _spawnPiece
_spawnPiece:
        sub rsp, 8
        ; addrof a.1.1{r0}, nextPiece
        lea rax, [var_5]
        ; load t.0.1{r0}, [a.1.1{r0}]
        mov al, [rax]
        ; addrof a.2.1{r1}, currentPiece
        lea rdi, [var_4]
        ; store [a.2.1{r1}], t.0.1{r0}
        mov [rdi], al
        ; call t.3.1{r0} = _randomPiece[] -> u8
        call _randomPiece
        ; addrof a.4.1{r1}, nextPiece
        lea rdi, [var_5]
        ; store [a.4.1{r1}], t.3.1{r0}
        mov [rdi], al
        ; const t.5.1{r0}, 0
        mov al, 0
        ; addrof a.6.1{r1}, currentRotation
        lea rdi, [var_6]
        ; store [a.6.1{r1}], t.5.1{r0}
        mov [rdi], al
        ; const t.7.1{r0}, 3
        mov al, 3
        ; addrof a.8.1{r1}, pieceX
        lea rdi, [var_7]
        ; store [a.8.1{r1}], t.7.1{r0}
        mov [rdi], al
        ; const t.9.1{r0}, 0
        mov al, 0
        ; addrof a.10.1{r1}, pieceY
        lea rdi, [var_8]
        ; store [a.10.1{r1}], t.9.1{r0}
        mov [rdi], al
        ; 294:2 if !_canPlace@u8@u8@i8@i8([ExprVarAccess[varName=currentPiece, index=4, scope=global, type=u8, varIsArray=false, location=294:15], ExprVarAccess[varName=currentRotation, index=6, scope=global, type=u8, varIsArray=false, location=294:29], ExprVarAccess[varName=pieceX, index=7, scope=global, type=i8, varIsArray=false, location=294:46], ExprVarAccess[varName=pieceY, index=8, scope=global, type=i8, varIsArray=false, location=294:54]])
        ; addrof a.12.1{r0}, currentPiece
        lea rax, [var_4]
        ; load t.13.1{r1}, [a.12.1{r0}]
        mov dil, [rax]
        ; addrof a.14.1{r0}, currentRotation
        lea rax, [var_6]
        ; load t.15.1{r2}, [a.14.1{r0}]
        mov sil, [rax]
        ; addrof a.16.1{r0}, pieceX
        lea rax, [var_7]
        ; load t.17.1{r3}, [a.16.1{r0}]
        mov dl, [rax]
        ; addrof a.18.1{r0}, pieceY
        lea rax, [var_8]
        ; load t.19.1{r4}, [a.18.1{r0}]
        mov cl, [rax]
        ; call t.11.1{r0} = _canPlace@u8@u8@i8@i8[t.13.1{r1}, t.15.1{r2}, t.17.1{r3}, t.19.1{r4}] -> bool
        call _canPlace@u8@u8@i8@i8
        ; branch t.11.1{r0} notequals 0: if_61_end
        cmp al, 0
        jne if_61_end
        ; const t.20.1{r0}, 1
        mov al, 1
        ; addrof a.21.1{r1}, gameOver
        lea rdi, [var_13]
        ; store [a.21.1{r1}], t.20.1{r0}
        mov [rdi], al
        ; addrof a.23.1{r1}, statusDirty
        lea rdi, [var_22]
        ; store [a.23.1{r1}], t.22.1{r0}
        mov [rdi], al
if_61_end:
        ; call _drawNext[]
        call _drawNext
        add rsp, 8
        ret

        ; void _lockActive
        ;   rsp+32: var row.1
        ;   rsp+33: var column.1
_lockActive:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; const t.6.1{r0}, 1
        mov al, 1
        ; addrof a.7.1{r1}, boardDirty
        lea rdi, [var_20]
        ; store [a.7.1{r1}], t.6.1{r0}
        mov [rdi], al
        ; addrof a.9.1{r0}, score
        lea rax, [var_9]
        ; load t.10.1{r0}, [a.9.1{r0}]
        mov ax, [rax]
        ; add t.8.1{r0}, 1
        add ax, 1
        ; addrof a.11.1{r1}, score
        lea rdi, [var_9]
        ; store [a.11.1{r1}], t.8.1{r0}
        mov [rdi], ax
        ; const t.12.1{r0}, 1
        mov al, 1
        ; addrof a.13.1{r1}, scoreDirty
        lea rdi, [var_21]
        ; store [a.13.1{r1}], t.12.1{r0}
        mov [rdi], al
        ; const index.1{r0}, 0
        mov al, 0
        ; 306:2 for index < 4
        ; move index.2{r8}, index.1{r0}
        mov bl, al
        jmp for_62
for_62_body:
        ; addrof a.14.1{r0}, currentPiece
        lea rax, [var_4]
        ; load t.15.1{r1}, [a.14.1{r0}]
        mov dil, [rax]
        ; addrof a.16.1{r0}, currentRotation
        lea rax, [var_6]
        ; load t.17.1{r2}, [a.16.1{r0}]
        mov sil, [rax]
        ; move index.2{r3}, index.2{r8}
        mov dl, bl
        ; call cell.1{r0} = _shapeCell@u8@u8@u8[t.15.1{r1}, t.17.1{r2}, index.2{r3}] -> u8
        call _shapeCell@u8@u8@u8
        ; addrof a.18.1{r1}, pieceY
        lea rdi, [var_8]
        ; load t.19.1{r1}, [a.18.1{r1}]
        mov dil, [rdi]
        ; move t.21.1{r2}, cell.1{r0}
        mov sil, al
        ; shiftright t.21.1{r2}, 2
        shr sil, 2
        ; cast t.20.1{r2}(i8), t.21.1{r2}(u8)
        ; move row.1{r3}, t.19.1{r1}
        mov dl, dil
        ; add row.1{r3}, t.20.1{r2}
        add dl, sil
        ; addrof a.22.1{r1}, pieceX
        lea rdi, [var_7]
        ; load t.23.1{r1}, [a.22.1{r1}]
        mov dil, [rdi]
        ; and t.25.1{r0}, 3
        and al, 3
        ; cast t.24.1{r0}(i8), t.25.1{r0}(u8)
        ; move column.1{r4}, t.23.1{r1}
        mov cl, dil
        ; add column.1{r4}, t.24.1{r0}
        add cl, al
        ; 310:3 if _visibleCell@i8@i8([ExprVarAccess[varName=row, index=2, scope=function, type=i8, varIsArray=false, location=310:18], ExprVarAccess[varName=column, index=3, scope=function, type=i8, varIsArray=false, location=310:23]])
        ; move row.1{r1}, row.1{r3}
        mov dil, dl
        ; addrof memVarAddr{r9}, row.1
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], row.1{r3}
        mov [r12], dl
        ; move column.1{r2}, column.1{r4}
        mov sil, cl
        ; addrof memVarAddr{r9}, column.1
        lea r12, [rsp+33]
        ; store [memVarAddr{r9}], column.1{r4}
        mov [r12], cl
        ; call t.26.1{r0} = _visibleCell@i8@i8[row.1{r1}, column.1{r2}] -> bool
        call _visibleCell@i8@i8
        ; branch t.26.1{r0} equals 0: for_62_continue
        cmp al, 0
        je for_62_continue
        ; addrof a.28.1{r0}, currentPiece
        lea rax, [var_4]
        ; load t.29.1{r0}, [a.28.1{r0}]
        mov al, [rax]
        ; add t.27.1{r0}, 1
        add al, 1
        ; addrof memVarAddr{r9}, row.1
        lea r12, [rsp+32]
        ; load row.1{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; cast t.34.1{r1}(u8), row.1{r1}(i8)
        ; mul t.33.1{r1}, 10
        movsx rdi, dil
        imul  rdi, 10
        ; addrof memVarAddr{r9}, column.1
        lea r12, [rsp+33]
        ; load column.1{r2}, [memVarAddr{r9}]
        mov sil, [r12]
        ; cast t.35.1{r2}(u8), column.1{r2}(i8)
        ; add t.32.1{r1}, t.35.1{r2}
        add dil, sil
        ; cast t.31.1{r1}(i64), t.32.1{r1}(u8)
        movzx rdi, dil
        ; addrof t.30.1{r2}, board
        lea rsi, [var_2]
        ; add t.30.2{r2}, t.31.1{r1}
        add rsi, rdi
        ; store [t.30.2{r2}], t.27.1{r0}
        mov [rsi], al
for_62_continue:
        ; move index.4{r0}, index.2{r8}
        mov al, bl
        ; add index.4{r0}, 1
        add al, 1
        ; move index.2{r8}, index.4{r0}
        mov bl, al
for_62:
        ; branch index.2{r8} lt 4: for_62_body
        cmp bl, 4
        jb for_62_body
        ; call cleared.1{r0} = _clearLines[] -> u8
        call _clearLines
        ; 316:2 if cleared == 1
        ; branch cleared.1{r0} equals 1: if_64_then
        cmp al, 1
        je if_64_then
        ; branch cleared.1{r0} notequals 2: if_65_else, if_65_then
        cmp al, 2
        jne if_65_else
        jmp if_65_then
if_64_then:
        ; addrof a.37.1{r1}, score
        lea rdi, [var_9]
        ; load t.38.1{r1}, [a.37.1{r1}]
        mov di, [rdi]
        ; add t.36.1{r1}, 100
        add di, 100
        ; addrof a.39.1{r2}, score
        lea rsi, [var_9]
        ; store [a.39.1{r2}], t.36.1{r1}
        mov [rsi], di
        jmp if_64_end
if_65_else:
        ; branch cleared.1{r0} notequals 3: if_66_else, if_66_then
        cmp al, 3
        jne if_66_else
        jmp if_66_then
if_65_then:
        ; addrof a.41.1{r1}, score
        lea rdi, [var_9]
        ; load t.42.1{r1}, [a.41.1{r1}]
        mov di, [rdi]
        ; add t.40.1{r1}, 300
        add di, 300
        ; addrof a.43.1{r2}, score
        lea rsi, [var_9]
        ; store [a.43.1{r2}], t.40.1{r1}
        mov [rsi], di
        jmp if_64_end
if_66_else:
        ; branch cleared.1{r0} notequals 4: if_64_end, if_67_then
        cmp al, 4
        jne if_64_end
        jmp if_67_then
if_66_then:
        ; addrof a.45.1{r1}, score
        lea rdi, [var_9]
        ; load t.46.1{r1}, [a.45.1{r1}]
        mov di, [rdi]
        ; add t.44.1{r1}, 500
        add di, 500
        ; addrof a.47.1{r2}, score
        lea rsi, [var_9]
        ; store [a.47.1{r2}], t.44.1{r1}
        mov [rsi], di
        jmp if_64_end
if_67_then:
        ; addrof a.49.1{r1}, score
        lea rdi, [var_9]
        ; load t.50.1{r1}, [a.49.1{r1}]
        mov di, [rdi]
        ; add t.48.1{r1}, 800
        add di, 800
        ; addrof a.51.1{r2}, score
        lea rsi, [var_9]
        ; store [a.51.1{r2}], t.48.1{r1}
        mov [rsi], di
if_64_end:
        ; branch cleared.1{r0} lteq 0: if_68_end
        cmp al, 0
        jbe if_68_end
        ; addrof a.53.1{r1}, linesCleared
        lea rdi, [var_12]
        ; load t.54.1{r1}, [a.53.1{r1}]
        mov di, [rdi]
        ; cast t.55.1{r0}(i16), cleared.1{r0}(u8)
        movzx ax, al
        ; add t.52.1{r1}, t.55.1{r0}
        add di, ax
        ; addrof a.56.1{r0}, linesCleared
        lea rax, [var_12]
        ; store [a.56.1{r0}], t.52.1{r1}
        mov [rax], di
        ; move t.59.1{r0}, t.59.1{r1}
        mov ax, di
        ; div t.57.1{r0}, 10
        movsx rax, ax
        cqo
        mov rcx, 10
        idiv rcx
        ; add newLevel.1{r0}, 1
        add ax, 1
        ; 331:3 if newLevel > level
        ; addrof a.60.1{r1}, level
        lea rdi, [var_11]
        ; load t.61.1{r1}, [a.60.1{r1}]
        mov di, [rdi]
        ; branch newLevel.1{r0} lteq t.61.1{r1}: if_68_end
        cmp ax, di
        jle if_68_end
        ; addrof a.63.1{r1}, level
        lea rdi, [var_11]
        ; store [a.63.1{r1}], t.62.1{r0}
        mov [rdi], ax
        ; const t.64.1{r0}, 1
        mov al, 1
        ; addrof a.65.1{r1}, statusDirty
        lea rdi, [var_22]
        ; store [a.65.1{r1}], t.64.1{r0}
        mov [rdi], al
if_68_end:
        ; 336:2 if score > highscore
        ; addrof a.66.1{r0}, score
        lea rax, [var_9]
        ; load t.67.1{r0}, [a.66.1{r0}]
        mov ax, [rax]
        ; addrof a.68.1{r1}, highscore
        lea rdi, [var_10]
        ; load t.69.1{r1}, [a.68.1{r1}]
        mov di, [rdi]
        ; branch t.67.1{r0} lteq t.69.1{r1}: if_70_end
        cmp ax, di
        jle if_70_end
        ; addrof a.71.1{r0}, score
        lea rax, [var_9]
        ; load t.70.1{r0}, [a.71.1{r0}]
        mov ax, [rax]
        ; addrof a.72.1{r1}, highscore
        lea rdi, [var_10]
        ; store [a.72.1{r1}], t.70.1{r0}
        mov [rdi], ax
if_70_end:
        ; call _spawnPiece[]
        call _spawnPiece
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
        ret

        ; bool _tryMove@bool
        ;   rsp+24: arg move
_tryMove@bool:
        sub rsp, 16
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        ; addrof a.2.1{r0}, pieceX
        lea rax, [var_7]
        ; load x.1{r0}, [a.2.1{r0}]
        mov al, [rax]
        ; 347:2 if move
        ; branch move{r1} notequals 0: if_71_then
        cmp dil, 0
        jne if_71_then
        ; add x.2{r0}, 1
        add al, 1
        ; move x.3{r8}, x.2{r0}
        mov bl, al
        jmp if_71_end
if_71_then:
        ; sub x.4{r0}, 1
        sub al, 1
        ; move x.3{r8}, x.4{r0}
        mov bl, al
if_71_end:
        ; 353:2 if !_canPlace@u8@u8@i8@i8([ExprVarAccess[varName=currentPiece, index=4, scope=global, type=u8, varIsArray=false, location=353:15], ExprVarAccess[varName=currentRotation, index=6, scope=global, type=u8, varIsArray=false, location=353:29], ExprVarAccess[varName=x, index=1, scope=function, type=i8, varIsArray=false, location=353:46], ExprVarAccess[varName=pieceY, index=8, scope=global, type=i8, varIsArray=false, location=353:49]])
        ; addrof a.4.1{r0}, currentPiece
        lea rax, [var_4]
        ; load t.5.1{r1}, [a.4.1{r0}]
        mov dil, [rax]
        ; addrof a.6.1{r0}, currentRotation
        lea rax, [var_6]
        ; load t.7.1{r2}, [a.6.1{r0}]
        mov sil, [rax]
        ; addrof a.8.1{r0}, pieceY
        lea rax, [var_8]
        ; load t.9.1{r4}, [a.8.1{r0}]
        mov cl, [rax]
        ; move x.3{r3}, x.3{r8}
        mov dl, bl
        ; call t.3.1{r0} = _canPlace@u8@u8@i8@i8[t.5.1{r1}, t.7.1{r2}, x.3{r3}, t.9.1{r4}] -> bool
        call _canPlace@u8@u8@i8@i8
        ; branch t.3.1{r0} equals 0: if_72_then
        cmp al, 0
        je if_72_then
        ; move t.10.1{r0}, x.3{r8}
        mov al, bl
        ; addrof a.11.1{r1}, pieceX
        lea rdi, [var_7]
        ; store [a.11.1{r1}], t.10.1{r0}
        mov [rdi], al
        ; const {r0}, 1
        mov al, 1
        jmp _tryMove@bool_ret
if_72_then:
        ; const {r0}, 0
        mov al, 0
_tryMove@bool_ret:
        ; restore clobbered non-volatile registers
        pop rbx
        pop r10
        pop r9
        add rsp, 16
        ret

        ; bool _rotateWithKicks@u8
        ;   rsp+32: arg nextRotation
        ;   rsp+33: var t.8.1
        ;   rsp+34: var t.6.1
        ;   rsp+35: var nextY.1
        ;   rsp+36: var yOffset.2
        ;   rsp+37: var xOffset.2
        ;   rsp+38: var x.1
        ;   rsp+39: var y.1
_rotateWithKicks@u8:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; move nextRotation{r8}, nextRotation{r1}
        mov bl, dil
        ; addrof a.7.1{r0}, pieceY
        lea rax, [var_8]
        ; load t.8.1{r0}, [a.7.1{r0}]
        mov al, [rax]
        ; addrof memVarAddr{r9}, t.8.1
        lea r12, [rsp+33]
        ; store [memVarAddr{r9}], t.8.1{r0}
        mov [r12], al
        ; addrof a.10.1{r0}, currentPiece
        lea rax, [var_4]
        ; load t.11.1{r1}, [a.10.1{r0}]
        mov dil, [rax]
        ; addrof a.12.1{r0}, currentRotation
        lea rax, [var_6]
        ; load t.13.1{r2}, [a.12.1{r0}]
        mov sil, [rax]
        ; call t.9.1{r0} = _lowestRow@u8@u8[t.11.1{r1}, t.13.1{r2}] -> i8
        call _lowestRow@u8@u8
        ; load t.8.1{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; add t.6.1{r1}, t.9.1{r0}
        add dil, al
        ; addrof memVarAddr{r9}, t.6.1
        lea r12, [rsp+34]
        ; store [memVarAddr{r9}], t.6.1{r1}
        mov [r12], dil
        ; addrof a.15.1{r0}, currentPiece
        lea rax, [var_4]
        ; load t.16.1{r1}, [a.15.1{r0}]
        mov dil, [rax]
        ; move nextRotation{r2}, nextRotation{r8}
        mov sil, bl
        ; call t.14.1{r0} = _lowestRow@u8@u8[t.16.1{r1}, nextRotation{r2}] -> i8
        call _lowestRow@u8@u8
        ; load t.6.1{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; move nextY.1{r5}, t.6.1{r1}
        mov r8b, dil
        ; sub nextY.1{r5}, t.14.1{r0}
        sub r8b, al
        ; 363:2 if _canPlace@u8@u8@i8@i8([ExprVarAccess[varName=currentPiece, index=4, scope=global, type=u8, varIsArray=false, location=363:14], ExprVarAccess[varName=nextRotation, index=0, scope=parameter, type=u8, varIsArray=false, location=363:28], ExprVarAccess[varName=pieceX, index=7, scope=global, type=i8, varIsArray=false, location=363:42], ExprVarAccess[varName=nextY, index=1, scope=function, type=i8, varIsArray=false, location=363:50]])
        ; addrof a.18.1{r0}, currentPiece
        lea rax, [var_4]
        ; load t.19.1{r1}, [a.18.1{r0}]
        mov dil, [rax]
        ; addrof a.20.1{r0}, pieceX
        lea rax, [var_7]
        ; load t.21.1{r3}, [a.20.1{r0}]
        mov dl, [rax]
        ; move nextRotation{r2}, nextRotation{r8}
        mov sil, bl
        ; move nextY.1{r4}, nextY.1{r5}
        mov cl, r8b
        ; addrof memVarAddr{r9}, nextY.1
        lea r12, [rsp+35]
        ; store [memVarAddr{r9}], nextY.1{r5}
        mov [r12], r8b
        ; call t.17.1{r0} = _canPlace@u8@u8@i8@i8[t.19.1{r1}, nextRotation{r2}, t.21.1{r3}, nextY.1{r4}] -> bool
        call _canPlace@u8@u8@i8@i8
        ; branch t.17.1{r0} notequals 0: if_73_then
        cmp al, 0
        jne if_73_then
        ; const yOffset.1{r0}, -1
        mov al, -1
        ; 369:2 for yOffset <= 1
        ; load nextY.1{r4}, [memVarAddr{r9}]
        mov cl, [r12]
        ; move yOffset.2{r1}, yOffset.2{r0}
        mov dil, al
        jmp for_74
for_74_body:
        ; addrof memVarAddr{r9}, nextY.1
        lea r12, [rsp+35]
        ; store [memVarAddr{r9}], nextY.1{r4}
        mov [r12], cl
        ; move yOffset.2{r0}, yOffset.2{r1}
        mov al, dil
        ; const xOffset.1{r1}, -1
        mov dil, -1
        ; 370:3 for xOffset <= 1
        ; addrof memVarAddr{r9}, yOffset.2
        lea r12, [rsp+36]
        ; store [memVarAddr{r9}], yOffset.2{r0}
        mov [r12], al
        ; move xOffset.2{r0}, xOffset.2{r1}
        mov al, dil
        jmp for_75
for_75_body:
        ; move xOffset.2{r1}, xOffset.2{r0}
        mov dil, al
        ; addrof memVarAddr{r9}, yOffset.2
        lea r12, [rsp+36]
        ; load yOffset.2{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; branch xOffset.2{r1} notequals 0: if_76_then
        cmp dil, 0
        jne if_76_then
        ; branch yOffset.2{r0} notequals 0: if_76_then
        cmp al, 0
        jne if_76_then
        ; addrof memVarAddr{r9}, xOffset.2
        lea r12, [rsp+37]
        ; store [memVarAddr{r9}], xOffset.2{r1}
        mov [r12], dil
        ; addrof memVarAddr{r9}, yOffset.2
        lea r12, [rsp+36]
        jmp for_75_continue
if_76_then:
        ; addrof a.26.1{r2}, pieceX
        lea rsi, [var_7]
        ; load t.27.1{r2}, [a.26.1{r2}]
        mov sil, [rsi]
        ; move x.1{r4}, t.27.1{r2}
        mov cl, sil
        ; add x.1{r4}, xOffset.2{r1}
        add cl, dil
        ; addrof memVarAddr{r9}, xOffset.2
        lea r12, [rsp+37]
        ; store [memVarAddr{r9}], xOffset.2{r1}
        mov [r12], dil
        ; addrof memVarAddr{r9}, nextY.1
        lea r12, [rsp+35]
        ; load nextY.1{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; move y.1{r5}, nextY.1{r1}
        mov r8b, dil
        ; add y.1{r5}, yOffset.2{r0}
        add r8b, al
        ; addrof memVarAddr{r9}, yOffset.2
        lea r12, [rsp+36]
        ; store [memVarAddr{r9}], yOffset.2{r0}
        mov [r12], al
        ; 374:5 if _canPlace@u8@u8@i8@i8([ExprVarAccess[varName=currentPiece, index=4, scope=global, type=u8, varIsArray=false, location=374:17], ExprVarAccess[varName=nextRotation, index=0, scope=parameter, type=u8, varIsArray=false, location=374:31], ExprVarAccess[varName=x, index=4, scope=function, type=i8, varIsArray=false, location=374:45], ExprVarAccess[varName=y, index=5, scope=function, type=i8, varIsArray=false, location=374:48]])
        ; addrof a.29.1{r0}, currentPiece
        lea rax, [var_4]
        ; load t.30.1{r1}, [a.29.1{r0}]
        mov dil, [rax]
        ; move nextRotation{r2}, nextRotation{r8}
        mov sil, bl
        ; move x.1{r3}, x.1{r4}
        mov dl, cl
        ; addrof memVarAddr{r9}, x.1
        lea r12, [rsp+38]
        ; store [memVarAddr{r9}], x.1{r4}
        mov [r12], cl
        ; move y.1{r4}, y.1{r5}
        mov cl, r8b
        ; addrof memVarAddr{r9}, y.1
        lea r12, [rsp+39]
        ; store [memVarAddr{r9}], y.1{r5}
        mov [r12], r8b
        ; call t.28.1{r0} = _canPlace@u8@u8@i8@i8[t.30.1{r1}, nextRotation{r2}, x.1{r3}, y.1{r4}] -> bool
        call _canPlace@u8@u8@i8@i8
        ; branch t.28.1{r0} notequals 0: if_78_then, for_75_continue
        cmp al, 0
        jne if_78_then
for_75_continue:
        ; addrof memVarAddr{r9}, xOffset.2
        lea r12, [rsp+37]
        ; load xOffset.2{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; add xOffset.5{r0}, 1
        add al, 1
for_75:
        ; branch xOffset.2{r0} lteq 1: for_75_body
        cmp al, 1
        jle for_75_body
        ; addrof memVarAddr{r9}, yOffset.2
        lea r12, [rsp+36]
        ; load yOffset.2{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; move yOffset.4{r0}, yOffset.2{r1}
        mov al, dil
        ; add yOffset.4{r0}, 1
        add al, 1
        ; move yOffset.2{r1}, yOffset.4{r0}
        mov dil, al
        ; addrof memVarAddr{r9}, nextY.1
        lea r12, [rsp+35]
        ; load nextY.1{r4}, [memVarAddr{r9}]
        mov cl, [r12]
        jmp for_74
if_73_then:
        ; move t.22.1{r0}, nextRotation{r8}
        mov al, bl
        ; addrof a.23.1{r1}, currentRotation
        lea rdi, [var_6]
        ; store [a.23.1{r1}], t.22.1{r0}
        mov [rdi], al
        ; addrof memVarAddr{r9}, nextY.1
        lea r12, [rsp+35]
        ; load nextY.1{r4}, [memVarAddr{r9}]
        mov cl, [r12]
        ; move t.24.1{r0}, nextY.1{r4}
        mov al, cl
        ; addrof a.25.1{r1}, pieceY
        lea rdi, [var_8]
        ; store [a.25.1{r1}], t.24.1{r0}
        mov [rdi], al
        ; const {r0}, 1
        mov al, 1
        jmp _rotateWithKicks@u8_ret
for_74:
        ; branch yOffset.2{r1} lteq 1: for_74_body
        cmp dil, 1
        jle for_74_body
        ; const {r0}, 0
        mov al, 0
        jmp _rotateWithKicks@u8_ret
if_78_then:
        ; move t.31.1{r1}, nextRotation{r8}
        mov dil, bl
        ; addrof a.32.1{r2}, currentRotation
        lea rsi, [var_6]
        ; store [a.32.1{r2}], t.31.1{r1}
        mov [rsi], dil
        ; addrof memVarAddr{r9}, x.1
        lea r12, [rsp+38]
        ; load x.1{r3}, [memVarAddr{r9}]
        mov dl, [r12]
        ; move t.33.1{r1}, x.1{r3}
        mov dil, dl
        ; addrof a.34.1{r2}, pieceX
        lea rsi, [var_7]
        ; store [a.34.1{r2}], t.33.1{r1}
        mov [rsi], dil
        ; addrof memVarAddr{r9}, y.1
        lea r12, [rsp+39]
        ; load y.1{r4}, [memVarAddr{r9}]
        mov cl, [r12]
        ; move t.35.1{r1}, y.1{r4}
        mov dil, cl
        ; addrof a.36.1{r2}, pieceY
        lea rsi, [var_8]
        ; store [a.36.1{r2}], t.35.1{r1}
        mov [rsi], dil
        ; const {r0}, 1
        mov al, 1
_rotateWithKicks@u8_ret:
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
        ret

        ; bool _tryRotate
_tryRotate:
        sub rsp, 8
        ; 388:9 return _rotateWithKicks@u8([ExprBinary[op=&, type=u8, left=ExprBinary[op=+, type=u8, left=ExprVarAccess[varName=currentRotation, index=6, scope=global, type=u8, varIsArray=false, location=388:26], right=ExprIntLiteral[value=3, type=u8, location=388:44], location=388:42], right=ExprIntLiteral[value=3, type=u8, location=388:49], location=388:47]])
        ; addrof a.3.1{r0}, currentRotation
        lea rax, [var_6]
        ; load t.4.1{r0}, [a.3.1{r0}]
        mov al, [rax]
        ; add t.2.1{r0}, 3
        add al, 3
        ; move t.1.1{r1}, t.2.1{r0}
        mov dil, al
        ; and t.1.1{r1}, 3
        and dil, 3
        ; call t.0.1{r0} = _rotateWithKicks@u8[t.1.1{r1}] -> bool
        call _rotateWithKicks@u8
        add rsp, 8
        ret

        ; bool _tryRotateClockwise
_tryRotateClockwise:
        sub rsp, 8
        ; 393:9 return _rotateWithKicks@u8([ExprBinary[op=&, type=u8, left=ExprBinary[op=+, type=u8, left=ExprVarAccess[varName=currentRotation, index=6, scope=global, type=u8, varIsArray=false, location=393:26], right=ExprIntLiteral[value=1, type=u8, location=393:44], location=393:42], right=ExprIntLiteral[value=3, type=u8, location=393:49], location=393:47]])
        ; addrof a.3.1{r0}, currentRotation
        lea rax, [var_6]
        ; load t.4.1{r0}, [a.3.1{r0}]
        mov al, [rax]
        ; add t.2.1{r0}, 1
        add al, 1
        ; move t.1.1{r1}, t.2.1{r0}
        mov dil, al
        ; and t.1.1{r1}, 3
        and dil, 3
        ; call t.0.1{r0} = _rotateWithKicks@u8[t.1.1{r1}] -> bool
        call _rotateWithKicks@u8
        add rsp, 8
        ret

        ; void _gravity
_gravity:
        sub rsp, 8
        ; 397:2 if _canPlace@u8@u8@i8@i8([ExprVarAccess[varName=currentPiece, index=4, scope=global, type=u8, varIsArray=false, location=397:14], ExprVarAccess[varName=currentRotation, index=6, scope=global, type=u8, varIsArray=false, location=397:28], ExprVarAccess[varName=pieceX, index=7, scope=global, type=i8, varIsArray=false, location=397:45], ExprBinary[op=+, type=i8, left=ExprVarAccess[varName=pieceY, index=8, scope=global, type=i8, varIsArray=false, location=397:53], right=ExprIntLiteral[value=1, type=i8, location=397:62], location=397:60]])
        ; addrof a.1.1{r0}, currentPiece
        lea rax, [var_4]
        ; load t.2.1{r1}, [a.1.1{r0}]
        mov dil, [rax]
        ; addrof a.3.1{r0}, currentRotation
        lea rax, [var_6]
        ; load t.4.1{r2}, [a.3.1{r0}]
        mov sil, [rax]
        ; addrof a.5.1{r0}, pieceX
        lea rax, [var_7]
        ; load t.6.1{r3}, [a.5.1{r0}]
        mov dl, [rax]
        ; addrof a.8.1{r0}, pieceY
        lea rax, [var_8]
        ; load t.9.1{r0}, [a.8.1{r0}]
        mov al, [rax]
        ; move t.7.1{r4}, t.9.1{r0}
        mov cl, al
        ; add t.7.1{r4}, 1
        add cl, 1
        ; call t.0.1{r0} = _canPlace@u8@u8@i8@i8[t.2.1{r1}, t.4.1{r2}, t.6.1{r3}, t.7.1{r4}] -> bool
        call _canPlace@u8@u8@i8@i8
        ; branch t.0.1{r0} notequals 0: if_79_then
        cmp al, 0
        jne if_79_then
        ; call _lockActive[]
        call _lockActive
        jmp _gravity_ret
if_79_then:
        ; addrof a.11.1{r0}, pieceY
        lea rax, [var_8]
        ; load t.12.1{r0}, [a.11.1{r0}]
        mov al, [rax]
        ; add t.10.1{r0}, 1
        add al, 1
        ; addrof a.13.1{r1}, pieceY
        lea rdi, [var_8]
        ; store [a.13.1{r1}], t.10.1{r0}
        mov [rdi], al
_gravity_ret:
        add rsp, 8
        ret

        ; void _hardDrop
_hardDrop:
        sub rsp, 8
        ; call t.0.1{r0} = _dropPositionY[] -> i8
        call _dropPositionY
        ; addrof a.1.1{r1}, pieceY
        lea rdi, [var_8]
        ; store [a.1.1{r1}], t.0.1{r0}
        mov [rdi], al
        ; call _lockActive[]
        call _lockActive
        add rsp, 8
        ret

        ; i16 _fallDelay
_fallDelay:
        sub rsp, 8
        ; const t.1.1{r0}, 40
        mov ax, 40
        ; addrof a.2.1{r1}, level
        lea rdi, [var_11]
        ; load t.3.1{r1}, [a.2.1{r1}]
        mov di, [rdi]
        ; div delay.1{r0}, t.3.1{r1}
        movsx rax, ax
        movsx rdi, di
        cqo
        idiv rdi
        ; move delay.1{r2}, delay.1{r0}
        mov si, ax
        ; 413:2 if delay < 1
        ; branch delay.1{r2} gteq 1: if_80_end
        cmp si, 1
        jge if_80_end
        ; const delay.3{r0}, 1
        mov ax, 1
if_80_end:
        ; 416:9 return delay
        add rsp, 8
        ret

        ; void _clearBoard
_clearBoard:
        sub rsp, 8
        ; const index.1{r0}, 0
        mov al, 0
        ; 420:2 for index < 160
        jmp for_81
for_81_body:
        ; const t.1.1{r1}, 0
        mov dil, 0
        ; cast t.3.1{r2}(i64), index.2{r0}(u8)
        movzx rsi, al
        ; addrof t.2.1{r3}, board
        lea rdx, [var_2]
        ; add t.2.2{r3}, t.3.1{r2}
        add rdx, rsi
        ; store [t.2.2{r3}], t.1.1{r1}
        mov [rdx], dil
        ; add index.3{r0}, 1
        add al, 1
for_81:
        ; branch index.2{r0} lt 160: for_81_body
        cmp al, 160
        jb for_81_body
        add rsp, 8
        ret

        ; bool _menuLoop
_menuLoop:
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        jmp while_82
or_84:
        ; branch key.1{r8} equals 113: if_83_then
        cmp bx, 113
        je if_83_then
        ; branch key.1{r8} equals 32: if_85_then
        cmp bx, 32
        je if_85_then
        ; branch key.1{r8} equals 13: if_85_then
        cmp bx, 13
        je if_85_then
        ; branch key.1{r8} equals 10: if_85_then
        cmp bx, 10
        je if_85_then
        ; 495:3 if gameOver && key == 82 || key == 114
        ; addrof a.1.1{r0}, gameOver
        lea rax, [var_13]
        ; load t.2.1{r0}, [a.1.1{r0}]
        mov al, [rax]
        ; branch t.2.1{r0} equals 0: while_82
        cmp al, 0
        je while_82
        ; branch key.1{r8} equals 82: if_88_then
        cmp bx, 82
        je if_88_then
        ; branch key.1{r8} equals 114: if_88_then, while_82
        cmp bx, 114
        je if_88_then
while_82:
        ; call key.1{r0} = _getChar[] -> i16
        call _getChar
        ; move key.1{r8}, key.1{r0}
        mov bx, ax
        ; 489:3 if key == 81 || key == 113
        ; branch key.1{r8} notequals 81: or_84, if_83_then
        cmp bx, 81
        jne or_84
if_83_then:
        ; const {r0}, 0
        mov al, 0
        jmp _menuLoop_ret
if_85_then:
        ; const {r0}, 1
        mov al, 1
        jmp _menuLoop_ret
if_88_then:
        ; const {r0}, 1
        mov al, 1
_menuLoop_ret:
        ; restore clobbered non-volatile registers
        pop rbx
        pop r10
        pop r9
        ret

        ; bool _gameLoop
        ;   rsp+32: var redrawNeeded.1
        ;   rsp+34: var key.1
        ;   rsp+36: var redrawNeeded.2
        ;   rsp+38: var key.3
        ;   rsp+40: var acted.1
        ;   rsp+41: var acted.2
_gameLoop:
        sub rsp, 24
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; const arg.0.0{r1}, 2
        mov di, 2
        ; const arg.0.1{r2}, 14
        mov si, 14
        ; call _setCursor@i16@i16[arg.0.0{r1}, arg.0.1{r2}]
        call _setCursor@i16@i16
        ; const t.4.1{r1}, [string-2]
        lea rdi, [string_2]
        ; call _printString@@u8[t.4.1{r1}]
        call _printString@@u8
        ; const arg.2.0{r1}, 21
        mov di, 21
        ; call _clearScreenRow@i16[arg.2.0{r1}]
        call _clearScreenRow@i16
        ; const arg.3.0{r1}, 22
        mov di, 22
        ; call _clearScreenRow@i16[arg.3.0{r1}]
        call _clearScreenRow@i16
        ; call _clearBoard[]
        call _clearBoard
        ; const t.5.1{r0}, 0
        mov ax, 0
        ; addrof a.6.1{r1}, score
        lea rdi, [var_9]
        ; store [a.6.1{r1}], t.5.1{r0}
        mov [rdi], ax
        ; const t.7.1{r0}, 1
        mov ax, 1
        ; addrof a.8.1{r1}, level
        lea rdi, [var_11]
        ; store [a.8.1{r1}], t.7.1{r0}
        mov [rdi], ax
        ; const t.9.1{r0}, 0
        mov ax, 0
        ; addrof a.10.1{r1}, linesCleared
        lea rdi, [var_12]
        ; store [a.10.1{r1}], t.9.1{r0}
        mov [rdi], ax
        ; const t.11.1{r0}, 0
        mov al, 0
        ; addrof a.12.1{r1}, gameOver
        lea rdi, [var_13]
        ; store [a.12.1{r1}], t.11.1{r0}
        mov [rdi], al
        ; addrof a.14.1{r1}, paused
        lea rdi, [var_14]
        ; store [a.14.1{r1}], t.13.1{r0}
        mov [rdi], al
        ; const t.15.1{r0}, 1
        mov al, 1
        ; addrof a.16.1{r1}, boardDirty
        lea rdi, [var_20]
        ; store [a.16.1{r1}], t.15.1{r0}
        mov [rdi], al
        ; addrof a.18.1{r1}, scoreDirty
        lea rdi, [var_21]
        ; store [a.18.1{r1}], t.17.1{r0}
        mov [rdi], al
        ; addrof a.20.1{r1}, statusDirty
        lea rdi, [var_22]
        ; store [a.20.1{r1}], t.19.1{r0}
        mov [rdi], al
        ; call t.21.1{r0} = _randomPiece[] -> u8
        call _randomPiece
        ; addrof a.22.1{r1}, nextPiece
        lea rdi, [var_5]
        ; store [a.22.1{r1}], t.21.1{r0}
        mov [rdi], al
        ; call _spawnPiece[]
        call _spawnPiece
        ; call _redrawActive[]
        call _redrawActive
        ; call _drawScore[]
        call _drawScore
        ; call _drawStatus[]
        call _drawStatus
        ; const fallCounter.1{r0}, 0
        mov ax, 0
        ; 525:2 while !gameOver
        ; move fallCounter.2{r8}, fallCounter.1{r0}
        mov bx, ax
        jmp while_91
while_91_body:
        ; const redrawNeeded.1{r0}, 0
        mov al, 0
        ; addrof memVarAddr{r9}, redrawNeeded.1
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], redrawNeeded.1{r0}
        mov [r12], al
        ; call key.1{r0} = _getCharNonBlocking[] -> i16
        call _getCharNonBlocking
        ; 532:3 if key == 0 && !paused
        ; branch key.1{r0} notequals 0: _gameLoop.no_critical_edge_52, and_93
        cmp ax, 0
        jne _gameLoop.no_critical_edge_52
        ; addrof memVarAddr{r9}, key.1
        lea r12, [rsp+34]
        ; store [memVarAddr{r9}], key.1{r0}
        mov [r12], ax
        jmp and_93
_gameLoop.no_critical_edge_52:
        ; addrof memVarAddr{r9}, key.1
        lea r12, [rsp+34]
        ; store [memVarAddr{r9}], key.1{r0}
        mov [r12], ax
        ; addrof memVarAddr{r9}, redrawNeeded.1
        lea r12, [rsp+32]
        ; load redrawNeeded.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; addrof memVarAddr{r9}, redrawNeeded.2
        lea r12, [rsp+36]
        ; store [memVarAddr{r9}], redrawNeeded.2{r0}
        mov [r12], al
        jmp if_92_end
and_93:
        ; addrof memVarAddr{r9}, key.1
        lea r12, [rsp+34]
        ; store [memVarAddr{r9}], key.1{r0}
        mov [r12], ax
        ; addrof memVarAddr{r9}, redrawNeeded.1
        lea r12, [rsp+32]
        ; load redrawNeeded.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; addrof a.25.1{r1}, paused
        lea rdi, [var_14]
        ; load t.26.1{r1}, [a.25.1{r1}]
        mov dil, [rdi]
        ; branch t.26.1{r1} equals 0: if_92_then
        cmp dil, 0
        je if_92_then
        ; addrof memVarAddr{r9}, redrawNeeded.2
        lea r12, [rsp+36]
        ; store [memVarAddr{r9}], redrawNeeded.2{r0}
        mov [r12], al
        jmp if_92_end
if_92_then:
        ; addrof memVarAddr{r9}, redrawNeeded.1
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], redrawNeeded.1{r0}
        mov [r12], al
        ; add fallCounter.4{r8}, 1
        add bx, 1
        ; 534:4 if fallCounter >= _fallDelay([])
        ; call t.27.1{r0} = _fallDelay[] -> i16
        call _fallDelay
        ; branch fallCounter.4{r8} gteq t.27.1{r0}: if_94_then
        cmp bx, ax
        jge if_94_then
        ; load redrawNeeded.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; addrof memVarAddr{r9}, redrawNeeded.2
        lea r12, [rsp+36]
        ; store [memVarAddr{r9}], redrawNeeded.2{r0}
        mov [r12], al
        jmp if_92_end
if_94_then:
        ; addrof memVarAddr{r9}, redrawNeeded.1
        lea r12, [rsp+32]
        ; load redrawNeeded.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; const fallCounter.5{r8}, 0
        mov bx, 0
        ; 536:5 if !gameOver
        ; addrof a.28.1{r1}, gameOver
        lea rdi, [var_13]
        ; load t.29.1{r1}, [a.28.1{r1}]
        mov dil, [rdi]
        ; branch t.29.1{r1} equals 0: if_95_then
        cmp dil, 0
        je if_95_then
        ; addrof memVarAddr{r9}, redrawNeeded.2
        lea r12, [rsp+36]
        ; store [memVarAddr{r9}], redrawNeeded.2{r0}
        mov [r12], al
        jmp if_92_end
if_95_then:
        ; call _gravity[]
        call _gravity
        ; const redrawNeeded.3{r0}, 1
        mov al, 1
        ; addrof memVarAddr{r9}, redrawNeeded.2
        lea r12, [rsp+36]
        ; store [memVarAddr{r9}], redrawNeeded.2{r0}
        mov [r12], al
if_92_end:
        ; addrof memVarAddr{r9}, key.1
        lea r12, [rsp+34]
        ; load key.1{r0}, [memVarAddr{r9}]
        mov ax, [r12]
        ; branch key.1{r0} equals 81: if_96_then
        cmp ax, 81
        je if_96_then
        ; branch key.1{r0} equals 113: if_96_then
        cmp ax, 113
        je if_96_then
        ; branch key.1{r0} lt 97: if_98_end
        cmp ax, 97
        jl if_98_end
        ; branch key.1{r0} gt 122: if_98_end
        cmp ax, 122
        jg if_98_end
        ; sub key.4{r0}, 32
        sub ax, 32
if_98_end:
        ; branch key.3{r0} notequals 80: if_100_end
        cmp ax, 80
        jne if_100_end
        ; addrof a.31.1{r1}, paused
        lea rdi, [var_14]
        ; load t.32.1{r1}, [a.31.1{r1}]
        mov dil, [rdi]
        ; notlog t.30.1{r1}, t.32.1{r1}
        or dil, dil
        sete dil
        ; addrof a.33.1{r2}, paused
        lea rsi, [var_14]
        ; store [a.33.1{r2}], t.30.1{r1}
        mov [rsi], dil
        ; const fallCounter.8{r1}, 0
        mov di, 0
        ; const t.34.1{r2}, 1
        mov sil, 1
        ; addrof a.35.1{r3}, statusDirty
        lea rdx, [var_22]
        ; store [a.35.1{r3}], t.34.1{r2}
        mov [rdx], sil
        ; move fallCounter.7{r8}, fallCounter.8{r1}
        mov bx, di
if_100_end:
        ; const acted.1{r1}, 0
        mov dil, 0
        ; 555:3 if key != 0 && !gameOver && !paused
        ; branch key.3{r0} notequals 0: and_103
        cmp ax, 0
        jne and_103
        ; move acted.2{r0}, acted.1{r1}
        mov al, dil
        jmp if_101_end
and_103:
        ; addrof a.36.1{r2}, gameOver
        lea rsi, [var_13]
        ; load t.37.1{r2}, [a.36.1{r2}]
        mov sil, [rsi]
        ; branch t.37.1{r2} equals 0: and_102
        cmp sil, 0
        je and_102
        ; move acted.2{r0}, acted.1{r1}
        mov al, dil
        jmp if_101_end
and_102:
        ; addrof a.38.1{r2}, paused
        lea rsi, [var_14]
        ; load t.39.1{r2}, [a.38.1{r2}]
        mov sil, [rsi]
        ; branch t.39.1{r2} equals 0: if_101_then
        cmp sil, 0
        je if_101_then
        ; move acted.2{r0}, acted.1{r1}
        mov al, dil
        ; addrof memVarAddr{r9}, acted.2
        lea r12, [rsp+41]
        ; store [memVarAddr{r9}], acted.2{r0}
        mov [r12], al
        jmp if_101_end
if_101_then:
        ; addrof memVarAddr{r9}, acted.1
        lea r12, [rsp+40]
        ; store [memVarAddr{r9}], acted.1{r1}
        mov [r12], dil
        ; branch key.3{r0} equals -8117: if_104_then
        cmp ax, -8117
        je if_104_then
        ; branch key.3{r0} equals 65: if_104_then
        cmp ax, 65
        je if_104_then
        ; branch key.3{r0} equals -8115: if_107_then
        cmp ax, -8115
        je if_107_then
        ; branch key.3{r0} notequals 68: if_107_else, if_107_then
        cmp ax, 68
        jne if_107_else
        ; addrof memVarAddr{r9}, key.3
        lea r12, [rsp+38]
        ; store [memVarAddr{r9}], key.3{r0}
        mov [r12], ax
        jmp if_107_then
if_104_then:
        ; 557:5 if _tryMove@bool([ExprBoolLiteral[value=true, location=557:16]])
        ; const t.41.1{r1}, 1
        mov dil, 1
        ; call t.40.1{r0} = _tryMove@bool[t.41.1{r1}] -> bool
        call _tryMove@bool
        ; branch t.40.1{r0} equals 0: _gameLoop.no_critical_edge_66, if_106_then
        cmp al, 0
        je _gameLoop.no_critical_edge_66
        jmp if_106_then
if_107_else:
        ; addrof memVarAddr{r9}, key.3
        lea r12, [rsp+38]
        ; store [memVarAddr{r9}], key.3{r0}
        mov [r12], ax
        ; branch key.3{r0} equals -8120: if_110_then, or_111
        cmp ax, -8120
        je if_110_then
        jmp or_111
_gameLoop.no_critical_edge_66:
        ; addrof memVarAddr{r9}, acted.1
        lea r12, [rsp+40]
        ; load acted.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        jmp if_101_end
if_106_then:
        ; const acted.4{r0}, 1
        mov al, 1
        ; addrof memVarAddr{r9}, acted.2
        lea r12, [rsp+41]
        ; store [memVarAddr{r9}], acted.2{r0}
        mov [r12], al
        jmp if_101_end
or_111:
        ; branch key.3{r0} notequals 87: if_110_else, if_110_then
        cmp ax, 87
        jne if_110_else
        ; addrof memVarAddr{r9}, key.3
        lea r12, [rsp+38]
        ; store [memVarAddr{r9}], key.3{r0}
        mov [r12], ax
        jmp if_110_then
if_107_then:
        ; 562:5 if _tryMove@bool([ExprBoolLiteral[value=false, location=562:16]])
        ; const t.43.1{r1}, 0
        mov dil, 0
        ; call t.42.1{r0} = _tryMove@bool[t.43.1{r1}] -> bool
        call _tryMove@bool
        ; branch t.42.1{r0} equals 0: _gameLoop.no_critical_edge_69, if_109_then
        cmp al, 0
        je _gameLoop.no_critical_edge_69
        jmp if_109_then
if_110_else:
        ; addrof memVarAddr{r9}, key.3
        lea r12, [rsp+38]
        ; store [memVarAddr{r9}], key.3{r0}
        mov [r12], ax
        ; branch key.3{r0} notequals 69: if_113_else, if_113_then
        cmp ax, 69
        jne if_113_else
        jmp if_113_then
_gameLoop.no_critical_edge_69:
        ; addrof memVarAddr{r9}, acted.1
        lea r12, [rsp+40]
        ; load acted.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        jmp if_101_end
if_109_then:
        ; const acted.6{r0}, 1
        mov al, 1
        ; addrof memVarAddr{r9}, acted.2
        lea r12, [rsp+41]
        ; store [memVarAddr{r9}], acted.2{r0}
        mov [r12], al
        jmp if_101_end
if_113_else:
        ; branch key.3{r0} equals -8112: if_115_then, or_116
        cmp ax, -8112
        je if_115_then
        ; addrof memVarAddr{r9}, key.3
        lea r12, [rsp+38]
        ; store [memVarAddr{r9}], key.3{r0}
        mov [r12], ax
        jmp or_116
if_113_then:
        ; 572:5 if _tryRotateClockwise([])
        ; call t.45.1{r0} = _tryRotateClockwise[] -> bool
        call _tryRotateClockwise
        ; branch t.45.1{r0} equals 0: _gameLoop.no_critical_edge_80, if_114_then
        cmp al, 0
        je _gameLoop.no_critical_edge_80
        jmp if_114_then
if_110_then:
        ; 567:5 if _tryRotate([])
        ; call t.44.1{r0} = _tryRotate[] -> bool
        call _tryRotate
        ; branch t.44.1{r0} equals 0: _gameLoop.no_critical_edge_72, if_112_then
        cmp al, 0
        je _gameLoop.no_critical_edge_72
        jmp if_112_then
or_116:
        ; addrof memVarAddr{r9}, key.3
        lea r12, [rsp+38]
        ; store [memVarAddr{r9}], key.3{r0}
        mov [r12], ax
        ; branch key.3{r0} notequals 83: if_115_else, if_115_then
        cmp ax, 83
        jne if_115_else
        jmp if_115_then
_gameLoop.no_critical_edge_80:
        ; addrof memVarAddr{r9}, acted.1
        lea r12, [rsp+40]
        ; load acted.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        jmp if_101_end
if_114_then:
        ; const acted.9{r0}, 1
        mov al, 1
        jmp if_101_end
_gameLoop.no_critical_edge_72:
        ; addrof memVarAddr{r9}, acted.1
        lea r12, [rsp+40]
        ; load acted.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        jmp if_101_end
if_112_then:
        ; const acted.8{r0}, 1
        mov al, 1
        ; addrof memVarAddr{r9}, acted.2
        lea r12, [rsp+41]
        ; store [memVarAddr{r9}], acted.2{r0}
        mov [r12], al
        jmp if_101_end
if_115_else:
        ; branch key.3{r0} equals 32: if_117_then
        cmp ax, 32
        je if_117_then
        ; branch key.3{r0} equals 13: if_117_then, or_118
        cmp ax, 13
        je if_117_then
        ; addrof memVarAddr{r9}, key.3
        lea r12, [rsp+38]
        ; store [memVarAddr{r9}], key.3{r0}
        mov [r12], ax
        jmp or_118
if_115_then:
        ; call _gravity[]
        call _gravity
        ; const acted.10{r0}, 1
        mov al, 1
        jmp if_101_end
or_118:
        ; addrof memVarAddr{r9}, key.3
        lea r12, [rsp+38]
        ; store [memVarAddr{r9}], key.3{r0}
        mov [r12], ax
        ; branch key.3{r0} equals 10: if_117_then
        cmp ax, 10
        je if_117_then
        ; addrof memVarAddr{r9}, acted.1
        lea r12, [rsp+40]
        ; load acted.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; addrof memVarAddr{r9}, acted.2
        lea r12, [rsp+41]
        ; store [memVarAddr{r9}], acted.2{r0}
        mov [r12], al
        jmp if_101_end
if_117_then:
        ; call _hardDrop[]
        call _hardDrop
        ; const acted.11{r0}, 1
        mov al, 1
if_101_end:
        ; branch acted.2{r0} notequals 0: if_120_then
        cmp al, 0
        jne if_120_then
        ; addrof memVarAddr{r9}, redrawNeeded.2
        lea r12, [rsp+36]
        ; load redrawNeeded.2{r0}, [memVarAddr{r9}]
        mov al, [r12]
        jmp if_120_end
if_120_then:
        ; const redrawNeeded.8{r0}, 1
        mov al, 1
        ; const fallCounter.11{r1}, 0
        mov di, 0
        ; move fallCounter.10{r8}, fallCounter.11{r1}
        mov bx, di
if_120_end:
        ; branch redrawNeeded.7{r0} equals 0: if_121_end
        cmp al, 0
        je if_121_end
        ; call _redrawActive[]
        call _redrawActive
if_121_end:
        ; 593:3 if scoreDirty
        ; addrof a.46.1{r0}, scoreDirty
        lea rax, [var_21]
        ; load t.47.1{r0}, [a.46.1{r0}]
        mov al, [rax]
        ; branch t.47.1{r0} equals 0: if_122_end
        cmp al, 0
        je if_122_end
        ; call _drawScore[]
        call _drawScore
if_122_end:
        ; 596:3 if statusDirty
        ; addrof a.48.1{r0}, statusDirty
        lea rax, [var_22]
        ; load t.49.1{r0}, [a.48.1{r0}]
        mov al, [rax]
        ; branch t.49.1{r0} equals 0: if_123_end
        cmp al, 0
        je if_123_end
        ; call _drawStatus[]
        call _drawStatus
if_123_end:
        ; 599:3 if !gameOver
        ; addrof a.50.1{r0}, gameOver
        lea rax, [var_13]
        ; load t.51.1{r0}, [a.50.1{r0}]
        mov al, [rax]
        ; branch t.51.1{r0} notequals 0: while_91
        cmp al, 0
        jne while_91
        ; call _waitFrame[]
        call _waitFrame
while_91:
        ; addrof a.23.1{r0}, gameOver
        lea rax, [var_13]
        ; load t.24.1{r0}, [a.23.1{r0}]
        mov al, [rax]
        ; branch t.24.1{r0} equals 0: while_91_body
        cmp al, 0
        je while_91_body
        ; const {r0}, 1
        mov al, 1
        jmp _gameLoop_ret
if_96_then:
        ; const {r0}, 0
        mov al, 0
_gameLoop_ret:
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 24
        ret

        ; void _drawMenu
_drawMenu:
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        ; const row.1{r0}, 0
        mov al, 0
        ; 611:3 for row < 24
        ; move row.2{r8}, row.1{r0}
        mov bl, al
        jmp for_125
for_125_body:
        ; cast t.1.1{r1}(i16), row.2{r8}(u8)
        movzx di, bl
        ; call _clearScreenRow@i16[t.1.1{r1}]
        call _clearScreenRow@i16
        ; move row.3{r0}, row.2{r8}
        mov al, bl
        ; add row.3{r0}, 1
        add al, 1
        ; move row.2{r8}, row.3{r0}
        mov bl, al
for_125:
        ; branch row.2{r8} lt 24: for_125_body
        cmp bl, 24
        jb for_125_body
        ; const arg.1.0{r1}, 0
        mov di, 0
        ; const arg.1.1{r2}, 0
        mov si, 0
        ; call _setCursor@i16@i16[arg.1.0{r1}, arg.1.1{r2}]
        call _setCursor@i16@i16
        ; const t.2.1{r1}, [string-5]
        lea rdi, [string_5]
        ; call _printString@@u8[t.2.1{r1}]
        call _printString@@u8
        ; const arg.3.0{r1}, 2
        mov di, 2
        ; const arg.3.1{r2}, 14
        mov si, 14
        ; call _setCursor@i16@i16[arg.3.0{r1}, arg.3.1{r2}]
        call _setCursor@i16@i16
        ; const t.3.1{r1}, [string-2]
        lea rdi, [string_2]
        ; call _printString@@u8[t.3.1{r1}]
        call _printString@@u8
        ; call _clearBoard[]
        call _clearBoard
        ; call _drawBoard[]
        call _drawBoard
        ; restore clobbered non-volatile registers
        pop rbx
        pop r10
        pop r9
        ret

        ; void _main
_main:
        sub rsp, 8
        ; begin initialize global variables
        ; const t.0.1{r0}, 0
        mov al, 0
        ; addrof a.1.1{r1}, nonBlockingEscapeState
        lea rdi, [var_0]
        ; store [a.1.1{r1}], t.0.1{r0}
        mov [rdi], al
        ; const t.2.1{r0}, 0
        mov eax, 0
        ; addrof a.3.1{r1}, __random__
        lea rdi, [var_1]
        ; store [a.3.1{r1}], t.2.1{r0}
        mov [rdi], eax
        ; const t.4.1{r0}, [string-0]
        lea rax, [string_0]
        ; addrof a.5.1{r1}, shapeData
        lea rdi, [var_3]
        ; store [a.5.1{r1}], t.4.1{r0}
        mov [rdi], rax
        ; const t.6.1{r0}, 0
        mov al, 0
        ; addrof a.7.1{r1}, currentPiece
        lea rdi, [var_4]
        ; store [a.7.1{r1}], t.6.1{r0}
        mov [rdi], al
        ; addrof a.9.1{r1}, nextPiece
        lea rdi, [var_5]
        ; store [a.9.1{r1}], t.8.1{r0}
        mov [rdi], al
        ; addrof a.11.1{r1}, currentRotation
        lea rdi, [var_6]
        ; store [a.11.1{r1}], t.10.1{r0}
        mov [rdi], al
        ; const t.12.1{r0}, 0
        mov al, 0
        ; addrof a.13.1{r1}, pieceX
        lea rdi, [var_7]
        ; store [a.13.1{r1}], t.12.1{r0}
        mov [rdi], al
        ; addrof a.15.1{r1}, pieceY
        lea rdi, [var_8]
        ; store [a.15.1{r1}], t.14.1{r0}
        mov [rdi], al
        ; const t.16.1{r0}, 0
        mov ax, 0
        ; addrof a.17.1{r1}, score
        lea rdi, [var_9]
        ; store [a.17.1{r1}], t.16.1{r0}
        mov [rdi], ax
        ; addrof a.19.1{r1}, highscore
        lea rdi, [var_10]
        ; store [a.19.1{r1}], t.18.1{r0}
        mov [rdi], ax
        ; addrof a.21.1{r1}, level
        lea rdi, [var_11]
        ; store [a.21.1{r1}], t.20.1{r0}
        mov [rdi], ax
        ; addrof a.23.1{r1}, linesCleared
        lea rdi, [var_12]
        ; store [a.23.1{r1}], t.22.1{r0}
        mov [rdi], ax
        ; const t.24.1{r0}, 0
        mov al, 0
        ; addrof a.25.1{r1}, gameOver
        lea rdi, [var_13]
        ; store [a.25.1{r1}], t.24.1{r0}
        mov [rdi], al
        ; addrof a.27.1{r1}, paused
        lea rdi, [var_14]
        ; store [a.27.1{r1}], t.26.1{r0}
        mov [rdi], al
        ; const t.28.1{r0}, 0
        mov al, 0
        ; addrof a.29.1{r1}, drawnX
        lea rdi, [var_15]
        ; store [a.29.1{r1}], t.28.1{r0}
        mov [rdi], al
        ; addrof a.31.1{r1}, drawnY
        lea rdi, [var_16]
        ; store [a.31.1{r1}], t.30.1{r0}
        mov [rdi], al
        ; const t.32.1{r0}, 0
        mov al, 0
        ; addrof a.33.1{r1}, drawnRotation
        lea rdi, [var_17]
        ; store [a.33.1{r1}], t.32.1{r0}
        mov [rdi], al
        ; addrof a.35.1{r1}, drawnPiece
        lea rdi, [var_18]
        ; store [a.35.1{r1}], t.34.1{r0}
        mov [rdi], al
        ; const t.36.1{r0}, 0
        mov al, 0
        ; addrof a.37.1{r1}, drawnValid
        lea rdi, [var_19]
        ; store [a.37.1{r1}], t.36.1{r0}
        mov [rdi], al
        ; addrof a.39.1{r1}, boardDirty
        lea rdi, [var_20]
        ; store [a.39.1{r1}], t.38.1{r0}
        mov [rdi], al
        ; addrof a.41.1{r1}, scoreDirty
        lea rdi, [var_21]
        ; store [a.41.1{r1}], t.40.1{r0}
        mov [rdi], al
        ; addrof a.43.1{r1}, statusDirty
        lea rdi, [var_22]
        ; store [a.43.1{r1}], t.42.1{r0}
        mov [rdi], al
        ; end initialize global variables
        ; const t.44.1{r0}, 0
        mov ax, 0
        ; const arg.0.0{r1}, 7439742
        mov edi, 7439742
        ; call _initRandom@i32[arg.0.0{r1}]
        call _initRandom@i32
        ; call _drawMenu[]
        call _drawMenu
        ; 630:2 while true
        jmp while_126
if_127_end:
        ; 638:3 if !_gameLoop([])
        ; call t.49.1{r0} = _gameLoop[] -> bool
        call _gameLoop
        ; branch t.49.1{r0} equals 0: while_126_break, while_126
        cmp al, 0
        je while_126_break
while_126:
        ; const arg.3.0{r1}, 21
        mov di, 21
        ; const arg.3.1{r2}, 0
        mov si, 0
        ; call _setCursor@i16@i16[arg.3.0{r1}, arg.3.1{r2}]
        call _setCursor@i16@i16
        ; const t.46.1{r1}, [string-11]
        lea rdi, [string_11]
        ; call _printString@@u8[t.46.1{r1}]
        call _printString@@u8
        ; const arg.5.0{r1}, 22
        mov di, 22
        ; const arg.5.1{r2}, 0
        mov si, 0
        ; call _setCursor@i16@i16[arg.5.0{r1}, arg.5.1{r2}]
        call _setCursor@i16@i16
        ; const t.47.1{r1}, [string-12]
        lea rdi, [string_12]
        ; call _printString@@u8[t.47.1{r1}]
        call _printString@@u8
        ; 635:3 if !_menuLoop([])
        ; call t.48.1{r0} = _menuLoop[] -> bool
        call _menuLoop
        ; branch t.48.1{r0} notequals 0: if_127_end, while_126_break
        cmp al, 0
        jne if_127_end
while_126_break:
        ; const arg.8.0{r1}, 23
        mov di, 23
        ; const arg.8.1{r2}, 0
        mov si, 0
        ; call _setCursor@i16@i16[arg.8.0{r1}, arg.8.1{r2}]
        call _setCursor@i16@i16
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

        ; i16 _____getChar
_____getChar:
        sub    rsp, 48
        xor    edi, edi
        mov    eax, 16
        mov    esi, 5401h
        mov    rdx, rsp
        syscall
        mov    r8d, [rsp+12]
        mov    r9w, [rsp+22]
        and    dword [rsp+12], not 4Ah
        mov    word [rsp+22], 100h
        mov    eax, 16
        mov    esi, 5402h
        syscall
        xor    eax, eax
        lea    rsi, [rsp+40]
        mov    edx, 1
        syscall
        mov    r10d, -1
        cmp    eax, 1
        jne    .restore
        movzx  r10d, byte [rsp+40]
.restore:
        mov    [rsp+12], r8d
        mov    [rsp+22], r9w
        mov    eax, 16
        mov    esi, 5402h
        mov    rdx, rsp
        syscall
        mov    eax, r10d
        add    rsp, 48
        ret

        ; i16 _____getCharNonBlocking
_____getCharNonBlocking:
        sub    rsp, 48
        xor    edi, edi
        mov    eax, 16
        mov    esi, 5401h
        mov    rdx, rsp
        syscall
        mov    r8d, [rsp+12]
        mov    r9w, [rsp+22]
        and    dword [rsp+12], not 4Ah
        mov    word [rsp+22], 0
        mov    eax, 16
        mov    esi, 5402h
        syscall
        xor    eax, eax
        lea    rsi, [rsp+40]
        mov    edx, 1
        syscall
        mov    r10d, -1
        cmp    eax, 1
        jne    .restore
        movzx  r10d, byte [rsp+40]
.restore:
        mov    [rsp+12], r8d
        mov    [rsp+22], r9w
        mov    eax, 16
        mov    esi, 5402h
        mov    rdx, rsp
        syscall
        mov    eax, r10d
        add    rsp, 48
        ret

        ; void _waitFrame
_waitFrame:
        sub  rsp, 10h
        mov  qword [rsp], 0
        mov  qword [rsp+8], 25000000
        mov  rdi, rsp
        xor  esi, esi
        mov  eax, 35
        syscall
        add  rsp, 10h
        ret

segment readable writable
        ; variable 0: nonBlockingEscapeState (u8/1)
        var_0 rb 1
        ; variable 1: __random__ (i32/4)
        var_1 rb 4
        ; variable 2: board[] (u8*/160)
        var_2 rb 160
        ; variable 3: shapeData (u8*/8)
        var_3 rb 8
        ; variable 4: currentPiece (u8/1)
        var_4 rb 1
        ; variable 5: nextPiece (u8/1)
        var_5 rb 1
        ; variable 6: currentRotation (u8/1)
        var_6 rb 1
        ; variable 7: pieceX (i8/1)
        var_7 rb 1
        ; variable 8: pieceY (i8/1)
        var_8 rb 1
        ; variable 9: score (i16/2)
        var_9 rb 2
        ; variable 10: highscore (i16/2)
        var_10 rb 2
        ; variable 11: level (i16/2)
        var_11 rb 2
        ; variable 12: linesCleared (i16/2)
        var_12 rb 2
        ; variable 13: gameOver (bool/1)
        var_13 rb 1
        ; variable 14: paused (bool/1)
        var_14 rb 1
        ; variable 15: drawnX (i8/1)
        var_15 rb 1
        ; variable 16: drawnY (i8/1)
        var_16 rb 1
        ; variable 17: drawnRotation (u8/1)
        var_17 rb 1
        ; variable 18: drawnPiece (u8/1)
        var_18 rb 1
        ; variable 19: drawnValid (bool/1)
        var_19 rb 1
        ; variable 20: boardDirty (bool/1)
        var_20 rb 1
        ; variable 21: scoreDirty (bool/1)
        var_21 rb 1
        ; variable 22: statusDirty (bool/1)
        var_22 rb 1

segment readable
        string_0 db 0x05, 0x06, 0x07, 0x08, 0x06, 0x07, 0x0a, 0x0b, 0x01, 0x02, 0x03, 0x06, 0x02, 0x03, 0x05, 0x06, 0x01, 0x02, 0x06, 0x07, 0x01, 0x05, 0x06, 0x07, 0x03, 0x05, 0x06, 0x07, 0x00
        string_1 db 0x1b, '[', 0x00
        string_2 db '+----------+', 0x00
        string_3 db 'Next', 0x00
        string_4 db '    ', 0x00
        string_5 db 'Tetris', 0x00
        string_6 db 'Score: ', 0x00
        string_7 db 'Highscore: ', 0x00
        string_8 db 'Game over!', 0x00
        string_9 db 'Paused', 0x00
        string_10 db 'Level ', 0x00
        string_11 db 'Space/Enter: start', 0x00
        string_12 db 'Q: quit', 0x00

