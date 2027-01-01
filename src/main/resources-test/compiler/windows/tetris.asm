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

        ; i16 _getCharNonBlocking
_getCharNonBlocking:
        ; save clobbered non-volatile registers
        push rbx
        sub rsp, 32
        jmp while_1
if_2_end:
        ; 62:3 if nonBlockingExtended
        ; addrof a.2.1{r0}, nonBlockingExtended
        lea rax, [var_0]
        ; load t.3.1{r0}, [a.2.1{r0}]
        mov al, [rax]
        ; branch t.3.1{r0} notequals 0: if_3_then
        cmp al, 0
        jne if_3_then
        ; branch c.1{r6} equals 0: if_5_then
        cmp bx, 0
        je if_5_then
        ; branch c.1{r6} notequals 224: if_5_end, if_5_then
        cmp bx, 224
        jne if_5_end
if_5_then:
        ; cast t.11.1{r0}(u8), c.1{r6}(i16)
        mov al, bl
        ; addrof a.12.1{r1}, nonBlockingPrefix
        lea rcx, [var_1]
        ; store [a.12.1{r1}], t.11.1{r0}
        mov [rcx], al
        ; const t.13.1{r0}, 1
        mov al, 1
        ; addrof a.14.1{r1}, nonBlockingExtended
        lea rcx, [var_0]
        ; store [a.14.1{r1}], t.13.1{r0}
        mov [rcx], al
while_1:
        ; call c.1{r0} = _____getCharNonBlocking[] -> i16
        call _____getCharNonBlocking
        ; move c.1{r6}, c.1{r0}
        mov bx, ax
        ; 59:3 if c == -1
        ; branch c.1{r6} notequals -1: if_2_end
        cmp bx, -1
        jne if_2_end
        ; const {r0}, 0
        mov ax, 0
        jmp _getCharNonBlocking_ret
if_3_then:
        ; const t.4.1{r1}, 0
        mov cl, 0
        ; addrof a.5.1{r2}, nonBlockingExtended
        lea rdx, [var_0]
        ; store [a.5.1{r2}], t.4.1{r1}
        mov [rdx], cl
        ; addrof a.6.1{r1}, nonBlockingPrefix
        lea rcx, [var_1]
        ; load t.7.1{r1}, [a.6.1{r1}]
        mov cl, [rcx]
        ; cast prefix.1{r1}(i16), t.7.1{r1}(u8)
        movzx cx, cl
        ; 65:4 if nonBlockingPrefix == 0
        ; addrof a.8.1{r2}, nonBlockingPrefix
        lea rdx, [var_1]
        ; load t.9.1{r2}, [a.8.1{r2}]
        mov dl, [rdx]
        ; branch t.9.1{r2} notequals 0: if_4_else, if_4_then
        cmp dl, 0
        jne if_4_else
        jmp if_4_then
if_5_end:
        ; 78:10 return c
        ; move c.1{r0}, c.1{r6}
        mov ax, bx
        jmp _getCharNonBlocking_ret
if_4_else:
        ; shiftleft prefix.2{r1}, 8
        sal cx, 8
        jmp if_4_end
if_4_then:
        ; const prefix.4{r1}, -256
        mov cx, -256
if_4_end:
        ; 71:18 return prefix | c
        ; or t.10.1{r1}, c.1{r6}
        or cx, bx
        ; move t.10.1{r0}, t.10.1{r1}
        mov ax, cx
_getCharNonBlocking_ret:
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop rbx
        ret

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

        ; void _printUint@i16
        ;   rsp+48: arg number
_printUint@i16:
        sub rsp, 8
        sub rsp, 32
        ; cast t.1.1{r1}(i64), number{r1}(i16)
        movsx rcx, cx
        ; call _printUint@i64[t.1.1{r1}]
        call _printUint@i64
        add rsp, 32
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
        jmp while_7
_printUint@i64.no_critical_edge_4:
        ; move pos.2{r0}, pos.3{r4}
        mov al, r9b
while_7:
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

        ; i64 _strlen@@u8
        ;   rsp+16: arg str
_strlen@@u8:
        sub rsp, 8
        ; const length.1{r0}, 0
        mov rax, 0
        ; 73:2 for *str != 0
        jmp for_9
for_9_body:
        ; add length.3{r0}, 1
        add rax, 1
        ; add str.2{r1}, 1
        add rcx, 1
for_9:
        ; load t.2.1{r2}, [str.1{r1}]
        mov dl, [rcx]
        ; branch t.2.1{r2} notequals 0: for_9_body
        cmp dl, 0
        jne for_9_body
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

        ; void _initRandom@i32
        ;   rsp+16: arg salt
_initRandom@i32:
        sub rsp, 8
        ; move t.1.1{r0}, salt{r1}
        mov eax, ecx
        ; addrof a.2.1{r1}, __random__
        lea rcx, [var_2]
        ; store [a.2.1{r1}], t.1.1{r0}
        mov [rcx], eax
        add rsp, 8
        ret

        ; i32 _random
_random:
        sub rsp, 8
        ; addrof a.5.1{r0}, __random__
        lea rax, [var_2]
        ; load r.1{r0}, [a.5.1{r0}]
        mov eax, [rax]
        ; move t.6.1{r1}, r.1{r0}
        mov ecx, eax
        ; and t.6.1{r1}, 524287
        and ecx, 524287
        ; mul b.1{r1}, 48271
        movsxd rcx, ecx
        imul  rcx, 48271
        ; shiftright t.7.1{r0}, 15
        sar eax, 15
        ; mul c.1{r0}, 48271
        movsxd rax, eax
        imul  rax, 48271
        ; move t.8.1{r2}, c.1{r0}
        mov edx, eax
        ; and t.8.1{r2}, 65535
        and edx, 65535
        ; shiftleft d.1{r2}, 15
        sal edx, 15
        ; shiftright t.10.1{r0}, 16
        sar eax, 16
        ; add t.9.1{r0}, b.1{r1}
        add eax, ecx
        ; add e.1{r0}, d.1{r2}
        add eax, edx
        ; move t.12.1{r1}, e.1{r0}
        mov ecx, eax
        ; and t.12.1{r1}, 2147483647
        and ecx, 2147483647
        ; shiftright t.13.1{r0}, 31
        sar eax, 31
        ; add t.11.1{r1}, t.13.1{r0}
        add ecx, eax
        ; addrof a.14.1{r0}, __random__
        lea rax, [var_2]
        ; store [a.14.1{r0}], t.11.1{r1}
        mov [rax], ecx
        ; 16:9 return __random__
        ; move t.16.1{r0}, t.16.1{r1}
        mov eax, ecx
        add rsp, 8
        ret

        ; i16 _random16
_random16:
        sub rsp, 8
        sub rsp, 32
        ; 20:25 return (i16) & 32767
        ; call t.2.1{r0} = _random[] -> i32
        call _random
        ; cast t.1.1{r0}(i16), t.2.1{r0}(i32)
        ; and t.0.1{r0}, 32767
        and ax, 32767
        add rsp, 32
        add rsp, 8
        ret

        ; u8 _shapeCell@u8@u8@u8
        ;   rsp+16: arg piece
        ;   rsp+24: arg rotation
        ;   rsp+32: arg index
_shapeCell@u8@u8@u8:
        sub rsp, 8
        ; move t.12.1{r0}, piece{r1}
        mov al, cl
        ; shiftleft t.12.1{r0}, 2
        shl al, 2
        ; add t.11.1{r0}, index{r3}
        add al, r8b
        ; cast t.10.1{r0}(i64), t.11.1{r0}(u8)
        movzx rax, al
        ; addrof a.13.1{r1}, shapeData
        lea rcx, [var_4]
        ; load t.9.1{r1}, [a.13.1{r1}]
        mov rcx, [rcx]
        ; add t.9.2{r1}, t.10.1{r0}
        add rcx, rax
        ; load t.8.1{r0}, [t.9.2{r1}]
        mov al, [rcx]
        ; sub cell.1{r0}, 1
        sub al, 1
        ; move row.1{r1}, cell.1{r0}
        mov cl, al
        ; shiftright row.1{r1}, 2
        shr cl, 2
        ; and column.1{r0}, 3
        and al, 3
        ; const turn.1{r3}, 0
        mov r8b, 0
        ; 60:2 for turn < rotation
        jmp for_10
for_10_body:
        ; const t.14.1{r4}, 3
        mov r9b, 3
        ; sub column.3{r4}, oldRow.1{r1}
        sub r9b, cl
        ; add turn.3{r3}, 1
        add r8b, 1
        ; move row.2{r1}, row.3{r0}
        mov cl, al
        ; move column.2{r0}, column.3{r4}
        mov al, r9b
for_10:
        ; branch turn.2{r3} lt rotation{r2}: for_10_body
        cmp r8b, dl
        jb for_10_body
        ; 65:20 return row << 2 | column
        ; shiftleft t.16.1{r1}, 2
        shl cl, 2
        ; or t.15.1{r1}, column.2{r0}
        or cl, al
        ; move t.15.1{r0}, t.15.1{r1}
        mov al, cl
        add rsp, 8
        ret

        ; i8 _lowestRow@u8@u8
        ;   rsp+64: arg piece
        ;   rsp+72: arg rotation
        ;   rsp+48: var lowest.2
        ;   rsp+49: var index.2
_lowestRow@u8@u8:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; move piece{r6}, piece{r1}
        mov bl, cl
        ; move rotation{r0}, rotation{r2}
        mov al, dl
        ; const lowest.1{r1}, 0
        mov cl, 0
        ; const index.1{r2}, 0
        mov dl, 0
        ; 70:2 for index < 4
        ; addrof memVarAddr{r7}, lowest.2
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], lowest.2{r1}
        mov [r12], cl
        ; move index.2{r4}, index.1{r2}
        mov r9b, dl
        ; addrof memVarAddr{r7}, rotation
        lea r12, [rsp+72]
        ; store [memVarAddr{r7}], rotation{r0}
        mov [r12], al
        ; move index.2{r3}, index.2{r4}
        mov r8b, r9b
        ; addrof memVarAddr{r7}, lowest.2
        lea r12, [rsp+48]
        jmp for_11
for_11_body:
        ; addrof memVarAddr{r7}, lowest.2
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], lowest.2{r1}
        mov [r12], cl
        ; move index.2{r4}, index.2{r3}
        mov r9b, r8b
        ; addrof memVarAddr{r7}, rotation
        lea r12, [rsp+72]
        ; load rotation{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; move piece{r1}, piece{r6}
        mov cl, bl
        ; move rotation{r2}, rotation{r0}
        mov dl, al
        ; addrof memVarAddr{r7}, index.2
        lea r12, [rsp+49]
        ; store [memVarAddr{r7}], index.2{r4}
        mov [r12], r9b
        ; call t.6.1{r0} = _shapeCell@u8@u8@u8[piece{r1}, rotation{r2}, index.2{r3}] -> u8
        call _shapeCell@u8@u8@u8
        ; shiftright t.5.1{r0}, 2
        shr al, 2
        ; cast row.1{r0}(i8), t.5.1{r0}(u8)
        ; 72:3 if row > lowest
        ; addrof memVarAddr{r7}, lowest.2
        lea r12, [rsp+48]
        ; load lowest.2{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; branch row.1{r0} gt lowest.2{r1}: for_11_continue
        cmp al, cl
        jg for_11_continue
        ; move lowest.3{r0}, lowest.2{r1}
        mov al, cl
for_11_continue:
        ; addrof memVarAddr{r7}, index.2
        lea r12, [rsp+49]
        ; load index.2{r3}, [memVarAddr{r7}]
        mov r8b, [r12]
        ; move index.4{r2}, index.2{r3}
        mov dl, r8b
        ; add index.4{r2}, 1
        add dl, 1
        ; move lowest.2{r1}, lowest.3{r0}
        mov cl, al
        ; move index.2{r3}, index.4{r2}
        mov r8b, dl
for_11:
        ; branch index.2{r3} lt 4: for_11_body
        cmp r8b, 4
        jb for_11_body
        ; 76:9 return lowest
        ; move lowest.2{r0}, lowest.2{r1}
        mov al, cl
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; bool _canPlace@u8@u8@i8@i8
        ;   rsp+64: arg piece
        ;   rsp+72: arg rotation
        ;   rsp+80: arg x
        ;   rsp+88: arg y
        ;   rsp+48: var width.1
        ;   rsp+49: var height.1
        ;   rsp+50: var index.2
_canPlace@u8@u8@i8@i8:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; move piece{r6}, piece{r1}
        mov bl, cl
        ; move rotation{r0}, rotation{r2}
        mov al, dl
        ; addrof memVarAddr{r7}, x
        lea r12, [rsp+80]
        ; store [memVarAddr{r7}], x{r3}
        mov [r12], r8b
        ; addrof memVarAddr{r7}, y
        lea r12, [rsp+88]
        ; store [memVarAddr{r7}], y{r4}
        mov [r12], r9b
        ; const width.1{r1}, 10
        mov cl, 10
        ; addrof memVarAddr{r7}, width.1
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], width.1{r1}
        mov [r12], cl
        ; const height.1{r1}, 16
        mov cl, 16
        ; addrof memVarAddr{r7}, height.1
        lea r12, [rsp+49]
        ; store [memVarAddr{r7}], height.1{r1}
        mov [r12], cl
        ; const index.1{r1}, 0
        mov cl, 0
        ; 82:2 for index < 4
        ; move index.2{r4}, index.1{r1}
        mov r9b, cl
        ; addrof memVarAddr{r7}, rotation
        lea r12, [rsp+72]
        ; store [memVarAddr{r7}], rotation{r0}
        mov [r12], al
        ; addrof memVarAddr{r7}, height.1
        lea r12, [rsp+49]
        ; load height.1{r5}, [memVarAddr{r7}]
        mov r10b, [r12]
        ; move index.2{r0}, index.2{r4}
        mov al, r9b
        ; addrof memVarAddr{r7}, width.1
        lea r12, [rsp+48]
        ; load width.1{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; addrof memVarAddr{r7}, y
        lea r12, [rsp+88]
        ; load y{r4}, [memVarAddr{r7}]
        mov r9b, [r12]
        jmp for_13
for_13_body:
        ; addrof memVarAddr{r7}, height.1
        lea r12, [rsp+49]
        ; store [memVarAddr{r7}], height.1{r5}
        mov [r12], r10b
        ; addrof memVarAddr{r7}, width.1
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], width.1{r1}
        mov [r12], cl
        ; addrof memVarAddr{r7}, x
        lea r12, [rsp+80]
        ; store [memVarAddr{r7}], x{r3}
        mov [r12], r8b
        ; addrof memVarAddr{r7}, y
        lea r12, [rsp+88]
        ; store [memVarAddr{r7}], y{r4}
        mov [r12], r9b
        ; move index.2{r4}, index.2{r0}
        mov r9b, al
        ; addrof memVarAddr{r7}, rotation
        lea r12, [rsp+72]
        ; load rotation{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; move piece{r1}, piece{r6}
        mov cl, bl
        ; move rotation{r2}, rotation{r0}
        mov dl, al
        ; move index.2{r3}, index.2{r4}
        mov r8b, r9b
        ; addrof memVarAddr{r7}, index.2
        lea r12, [rsp+50]
        ; store [memVarAddr{r7}], index.2{r4}
        mov [r12], r9b
        ; call cell.1{r0} = _shapeCell@u8@u8@u8[piece{r1}, rotation{r2}, index.2{r3}] -> u8
        call _shapeCell@u8@u8@u8
        ; move t.12.1{r1}, cell.1{r0}
        mov cl, al
        ; shiftright t.12.1{r1}, 2
        shr cl, 2
        ; cast cellRow.1{r1}(i8), t.12.1{r1}(u8)
        ; and t.13.1{r0}, 3
        and al, 3
        ; cast cellColumn.1{r0}(i8), t.13.1{r0}(u8)
        ; addrof memVarAddr{r7}, x
        lea r12, [rsp+80]
        ; load x{r3}, [memVarAddr{r7}]
        mov r8b, [r12]
        ; move boardX.1{r2}, x{r3}
        mov dl, r8b
        ; add boardX.1{r2}, cellColumn.1{r0}
        add dl, al
        ; addrof memVarAddr{r7}, y
        lea r12, [rsp+88]
        ; load y{r4}, [memVarAddr{r7}]
        mov r9b, [r12]
        ; move boardY.1{r0}, y{r4}
        mov al, r9b
        ; add boardY.1{r0}, cellRow.1{r1}
        add al, cl
        ; 89:3 if boardX < 0 || boardX >= width || boardY >= height
        ; branch boardX.1{r2} lt 0: if_14_then
        cmp dl, 0
        jl if_14_then
        ; addrof memVarAddr{r7}, width.1
        lea r12, [rsp+48]
        ; load width.1{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; branch boardX.1{r2} gteq width.1{r1}: if_14_then
        cmp dl, cl
        jge if_14_then
        ; addrof memVarAddr{r7}, height.1
        lea r12, [rsp+49]
        ; load height.1{r5}, [memVarAddr{r7}]
        mov r10b, [r12]
        ; branch boardY.1{r0} gteq height.1{r5}: if_14_then
        cmp al, r10b
        jge if_14_then
        ; branch boardY.1{r0} lt 0: for_13_continue
        cmp al, 0
        jl for_13_continue
        ; 93:4 if [...] != 0
        ; cast t.19.1{r0}(u8), boardY.1{r0}(i8)
        ; mul t.18.1{r0}, 10
        movsx rax, al
        imul  rax, 10
        ; cast t.20.1{r2}(u8), boardX.1{r2}(i8)
        ; add t.17.1{r0}, t.20.1{r2}
        add al, dl
        ; cast t.16.1{r0}(i64), t.17.1{r0}(u8)
        movzx rax, al
        ; addrof t.15.1{r2}, board
        lea rdx, [var_3]
        ; add t.15.2{r2}, t.16.1{r0}
        add rdx, rax
        ; load t.14.1{r0}, [t.15.2{r2}]
        mov al, [rdx]
        ; branch t.14.1{r0} notequals 0: if_18_then, for_13_continue
        cmp al, 0
        jne if_18_then
for_13_continue:
        ; addrof memVarAddr{r7}, index.2
        lea r12, [rsp+50]
        ; load index.2{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; add index.4{r0}, 1
        add al, 1
for_13:
        ; branch index.2{r0} lt 4: for_13_body
        cmp al, 4
        jb for_13_body
        ; const {r0}, 1
        mov al, 1
        jmp _canPlace@u8@u8@i8@i8_ret
if_18_then:
        ; const {r0}, 0
        mov al, 0
        jmp _canPlace@u8@u8@i8@i8_ret
if_14_then:
        ; const {r0}, 0
        mov al, 0
_canPlace@u8@u8@i8@i8_ret:
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; bool _visibleCell@i8@i8
        ;   rsp+16: arg row
        ;   rsp+24: arg column
_visibleCell@i8@i8:
        sub rsp, 8
        ; 102:55 return row >= 0 && row < 16 && column >= 0 && column < 10
        ; 102:55 logic and
        ; 102:40 logic and
        ; 102:18 logic and
        ; gteq t.2.1{r0}, row{r1}, 0
        cmp cl, 0
        setge al
        ; branch t.2.1{r0} equals 0: and_next_21
        cmp al, 0
        je and_next_21
        ; lt t.2.3{r0}, row{r1}, 16
        cmp cl, 16
        setl al
and_next_21:
        ; branch t.2.2{r0} equals 0: and_next_20
        cmp al, 0
        je and_next_20
        ; gteq t.2.5{r0}, column{r2}, 0
        cmp dl, 0
        setge al
and_next_20:
        ; branch t.2.4{r0} equals 0: _visibleCell@i8@i8_ret
        cmp al, 0
        je _visibleCell@i8@i8_ret
        ; lt t.2.7{r0}, column{r2}, 10
        cmp dl, 10
        setl al
_visibleCell@i8@i8_ret:
        add rsp, 8
        ret

        ; i8 _dropPositionY
_dropPositionY:
        ; save clobbered non-volatile registers
        push rbx
        sub rsp, 32
        ; addrof a.1.1{r0}, pieceY
        lea rax, [var_9]
        ; load y.1{r0}, [a.1.1{r0}]
        mov al, [rax]
        ; 107:2 while _canPlace@u8@u8@i8@i8([ExprVarAccess[varName=currentPiece, index=5, scope=global, type=u8, varIsArray=false, location=107:17], ExprVarAccess[varName=currentRotation, index=7, scope=global, type=u8, varIsArray=false, location=107:31], ExprVarAccess[varName=pieceX, index=8, scope=global, type=i8, varIsArray=false, location=107:48], ExprBinary[op=+, type=i8, left=ExprVarAccess[varName=y, index=0, scope=function, type=i8, varIsArray=false, location=107:56], right=ExprIntLiteral[value=1, type=i8, location=107:60], location=107:58]])
        ; move y.2{r6}, y.1{r0}
        mov bl, al
        jmp while_22
while_22_body:
        ; move y.3{r0}, y.2{r6}
        mov al, bl
        ; add y.3{r0}, 1
        add al, 1
        ; move y.2{r6}, y.3{r0}
        mov bl, al
while_22:
        ; addrof a.3.1{r0}, currentPiece
        lea rax, [var_5]
        ; load t.4.1{r1}, [a.3.1{r0}]
        mov cl, [rax]
        ; addrof a.5.1{r0}, currentRotation
        lea rax, [var_7]
        ; load t.6.1{r2}, [a.5.1{r0}]
        mov dl, [rax]
        ; addrof a.7.1{r0}, pieceX
        lea rax, [var_8]
        ; load t.8.1{r3}, [a.7.1{r0}]
        mov r8b, [rax]
        ; move t.9.1{r4}, y.2{r6}
        mov r9b, bl
        ; add t.9.1{r4}, 1
        add r9b, 1
        ; call t.2.1{r0} = _canPlace@u8@u8@i8@i8[t.4.1{r1}, t.6.1{r2}, t.8.1{r3}, t.9.1{r4}] -> bool
        call _canPlace@u8@u8@i8@i8
        ; branch t.2.1{r0} notequals 0: while_22_body
        cmp al, 0
        jne while_22_body
        ; 110:9 return y
        ; move y.2{r0}, y.2{r6}
        mov al, bl
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop rbx
        ret

        ; void _printCell@u8
        ;   rsp+48: arg value
_printCell@u8:
        sub rsp, 8
        sub rsp, 32
        ; const chr.1{r0}, 32
        mov al, 32
        ; 115:2 if value != 0
        ; branch value{r1} notequals 0: if_23_then
        cmp cl, 0
        jne if_23_then
        ; move chr.2{r1}, chr.1{r0}
        mov cl, al
        jmp if_23_end
if_23_then:
        ; move chr.3{r0}, value{r1}
        mov al, cl
        ; add chr.3{r0}, 48
        add al, 48
        ; move chr.2{r1}, chr.3{r0}
        mov cl, al
if_23_end:
        ; call _printChar@u8[chr.2{r1}]
        call _printChar@u8
        add rsp, 32
        add rsp, 8
        ret

        ; void _clearScreenRow@i16
        ;   rsp+48: arg row
_clearScreenRow@i16:
        ; save clobbered non-volatile registers
        push rbx
        sub rsp, 32
        ; const arg.0.1{r2}, 0
        mov dx, 0
        ; call _setCursor@i16@i16[row{r1}, arg.0.1{r2}]
        call _setCursor@i16@i16
        ; const column.1{r0}, 0
        mov al, 0
        ; 123:2 for column < 40
        ; move column.2{r6}, column.1{r0}
        mov bl, al
        jmp for_24
for_24_body:
        ; const arg.1.0{r1}, 32
        mov cl, 32
        ; call _printChar@u8[arg.1.0{r1}]
        call _printChar@u8
        ; move column.3{r0}, column.2{r6}
        mov al, bl
        ; add column.3{r0}, 1
        add al, 1
        ; move column.2{r6}, column.3{r0}
        mov bl, al
for_24:
        ; branch column.2{r6} lt 40: for_24_body
        cmp bl, 40
        jb for_24_body
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop rbx
        ret

        ; void _drawBoard
        ;   rsp+48: var column.2
_drawBoard:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; const row.1{r0}, 0
        mov al, 0
        ; 129:2 for row < 16
        ; move row.2{r6}, row.1{r0}
        mov bl, al
        jmp for_25
for_25_body:
        ; move t.3.1{r0}, row.2{r6}
        mov al, bl
        ; add t.3.1{r0}, 3
        add al, 3
        ; cast t.2.1{r1}(i16), t.3.1{r0}(u8)
        movzx cx, al
        ; const arg.0.1{r2}, 14
        mov dx, 14
        ; call _setCursor@i16@i16[t.2.1{r1}, arg.0.1{r2}]
        call _setCursor@i16@i16
        ; const arg.1.0{r1}, 124
        mov cl, 124
        ; call _printChar@u8[arg.1.0{r1}]
        call _printChar@u8
        ; const column.1{r0}, 0
        mov al, 0
        ; 132:3 for column < 10
        jmp for_26
for_26_body:
        ; move t.8.1{r1}, row.2{r6}
        mov cl, bl
        ; mul t.8.1{r1}, 10
        movsx rcx, cl
        imul  rcx, 10
        ; add t.7.1{r1}, column.2{r0}
        add cl, al
        ; addrof memVarAddr{r7}, column.2
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], column.2{r0}
        mov [r12], al
        ; cast t.6.1{r0}(i64), t.7.1{r1}(u8)
        movzx rax, cl
        ; addrof t.5.1{r1}, board
        lea rcx, [var_3]
        ; add t.5.2{r1}, t.6.1{r0}
        add rcx, rax
        ; load t.4.1{r1}, [t.5.2{r1}]
        mov cl, [rcx]
        ; call _printCell@u8[t.4.1{r1}]
        call _printCell@u8
        ; load column.2{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; add column.3{r0}, 1
        add al, 1
for_26:
        ; branch column.2{r0} lt 10: for_26_body
        cmp al, 10
        jb for_26_body
        ; const arg.3.0{r1}, 124
        mov cl, 124
        ; call _printChar@u8[arg.3.0{r1}]
        call _printChar@u8
        ; move row.4{r0}, row.2{r6}
        mov al, bl
        ; add row.4{r0}, 1
        add al, 1
        ; move row.2{r6}, row.4{r0}
        mov bl, al
for_25:
        ; branch row.2{r6} lt 16: for_25_body
        cmp bl, 16
        jb for_25_body
        ; const arg.4.0{r1}, 19
        mov cx, 19
        ; const arg.4.1{r2}, 14
        mov dx, 14
        ; call _setCursor@i16@i16[arg.4.0{r1}, arg.4.1{r2}]
        call _setCursor@i16@i16
        ; const t.9.1{r1}, [string-1]
        lea rcx, [string_1]
        ; call _printString@@u8[t.9.1{r1}]
        call _printString@@u8
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; void _drawActive
        ;   rsp+48: var row.1
        ;   rsp+49: var column.1
_drawActive:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; 142:2 if gameOver
        ; addrof a.4.1{r0}, gameOver
        lea rax, [var_14]
        ; load t.5.1{r0}, [a.4.1{r0}]
        mov al, [rax]
        ; branch t.5.1{r0} notequals 0: _drawActive_ret
        cmp al, 0
        jne _drawActive_ret
        ; const index.1{r0}, 0
        mov al, 0
        ; 145:2 for index < 4
        ; move index.2{r6}, index.1{r0}
        mov bl, al
        jmp for_28
for_28_body:
        ; addrof a.6.1{r0}, currentPiece
        lea rax, [var_5]
        ; load t.7.1{r1}, [a.6.1{r0}]
        mov cl, [rax]
        ; addrof a.8.1{r0}, currentRotation
        lea rax, [var_7]
        ; load t.9.1{r2}, [a.8.1{r0}]
        mov dl, [rax]
        ; move index.2{r3}, index.2{r6}
        mov r8b, bl
        ; call cell.1{r0} = _shapeCell@u8@u8@u8[t.7.1{r1}, t.9.1{r2}, index.2{r3}] -> u8
        call _shapeCell@u8@u8@u8
        ; addrof a.10.1{r1}, pieceY
        lea rcx, [var_9]
        ; load t.11.1{r1}, [a.10.1{r1}]
        mov cl, [rcx]
        ; move t.13.1{r2}, cell.1{r0}
        mov dl, al
        ; shiftright t.13.1{r2}, 2
        shr dl, 2
        ; cast t.12.1{r2}(i8), t.13.1{r2}(u8)
        ; move row.1{r3}, t.11.1{r1}
        mov r8b, cl
        ; add row.1{r3}, t.12.1{r2}
        add r8b, dl
        ; addrof a.14.1{r1}, pieceX
        lea rcx, [var_8]
        ; load t.15.1{r1}, [a.14.1{r1}]
        mov cl, [rcx]
        ; and t.17.1{r0}, 3
        and al, 3
        ; cast t.16.1{r0}(i8), t.17.1{r0}(u8)
        ; move column.1{r4}, t.15.1{r1}
        mov r9b, cl
        ; add column.1{r4}, t.16.1{r0}
        add r9b, al
        ; 149:3 if _visibleCell@i8@i8([ExprVarAccess[varName=row, index=2, scope=function, type=i8, varIsArray=false, location=149:18], ExprVarAccess[varName=column, index=3, scope=function, type=i8, varIsArray=false, location=149:23]])
        ; move row.1{r1}, row.1{r3}
        mov cl, r8b
        ; addrof memVarAddr{r7}, row.1
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], row.1{r3}
        mov [r12], r8b
        ; move column.1{r2}, column.1{r4}
        mov dl, r9b
        ; addrof memVarAddr{r7}, column.1
        lea r12, [rsp+49]
        ; store [memVarAddr{r7}], column.1{r4}
        mov [r12], r9b
        ; call t.18.1{r0} = _visibleCell@i8@i8[row.1{r1}, column.1{r2}] -> bool
        call _visibleCell@i8@i8
        ; branch t.18.1{r0} equals 0: for_28_continue
        cmp al, 0
        je for_28_continue
        ; addrof memVarAddr{r7}, row.1
        lea r12, [rsp+48]
        ; load row.1{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; move t.20.1{r0}, row.1{r1}
        mov al, cl
        ; add t.20.1{r0}, 3
        add al, 3
        ; cast t.19.1{r1}(i16), t.20.1{r0}(i8)
        movsx cx, al
        ; addrof memVarAddr{r7}, column.1
        lea r12, [rsp+49]
        ; load column.1{r2}, [memVarAddr{r7}]
        mov dl, [r12]
        ; move t.23.1{r0}, column.1{r2}
        mov al, dl
        ; add t.23.1{r0}, 14
        add al, 14
        ; add t.22.1{r0}, 1
        add al, 1
        ; cast t.21.1{r2}(i16), t.22.1{r0}(i8)
        movsx dx, al
        ; call _setCursor@i16@i16[t.19.1{r1}, t.21.1{r2}]
        call _setCursor@i16@i16
        ; addrof a.25.1{r0}, currentPiece
        lea rax, [var_5]
        ; load t.26.1{r0}, [a.25.1{r0}]
        mov al, [rax]
        ; move t.24.1{r1}, t.26.1{r0}
        mov cl, al
        ; add t.24.1{r1}, 1
        add cl, 1
        ; call _printCell@u8[t.24.1{r1}]
        call _printCell@u8
for_28_continue:
        ; move index.4{r0}, index.2{r6}
        mov al, bl
        ; add index.4{r0}, 1
        add al, 1
        ; move index.2{r6}, index.4{r0}
        mov bl, al
for_28:
        ; branch index.2{r6} lt 4: for_28_body, _drawActive_ret
        cmp bl, 4
        jb for_28_body
_drawActive_ret:
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; void _drawNext
_drawNext:
        ; save clobbered non-volatile registers
        push rbx
        sub rsp, 32
        ; const arg.0.0{r1}, 2
        mov cx, 2
        ; const arg.0.1{r2}, 28
        mov dx, 28
        ; call _setCursor@i16@i16[arg.0.0{r1}, arg.0.1{r2}]
        call _setCursor@i16@i16
        ; const t.5.1{r1}, [string-2]
        lea rcx, [string_2]
        ; call _printString@@u8[t.5.1{r1}]
        call _printString@@u8
        ; const row.1{r0}, 0
        mov al, 0
        ; 159:2 for row < 4
        ; move row.2{r6}, row.1{r0}
        mov bl, al
        jmp for_30
for_30_body:
        ; move t.7.1{r0}, row.2{r6}
        mov al, bl
        ; add t.7.1{r0}, 3
        add al, 3
        ; cast t.6.1{r1}(i16), t.7.1{r0}(u8)
        movzx cx, al
        ; const arg.2.1{r2}, 28
        mov dx, 28
        ; call _setCursor@i16@i16[t.6.1{r1}, arg.2.1{r2}]
        call _setCursor@i16@i16
        ; const t.8.1{r1}, [string-3]
        lea rcx, [string_3]
        ; call _printString@@u8[t.8.1{r1}]
        call _printString@@u8
        ; move row.3{r0}, row.2{r6}
        mov al, bl
        ; add row.3{r0}, 1
        add al, 1
        ; move row.2{r6}, row.3{r0}
        mov bl, al
for_30:
        ; branch row.2{r6} lt 4: for_30_body
        cmp bl, 4
        jb for_30_body
        ; const index.1{r0}, 0
        mov al, 0
        ; 163:2 for index < 4
        ; move index.2{r6}, index.1{r0}
        mov bl, al
        jmp for_31
for_31_body:
        ; addrof a.9.1{r0}, nextPiece
        lea rax, [var_6]
        ; load t.10.1{r1}, [a.9.1{r0}]
        mov cl, [rax]
        ; move index.2{r3}, index.2{r6}
        mov r8b, bl
        ; const arg.4.1{r2}, 0
        mov dl, 0
        ; call cell.1{r0} = _shapeCell@u8@u8@u8[t.10.1{r1}, arg.4.1{r2}, index.2{r3}] -> u8
        call _shapeCell@u8@u8@u8
        ; move t.12.1{r1}, cell.1{r0}
        mov cl, al
        ; shiftright t.12.1{r1}, 2
        shr cl, 2
        ; cast t.11.1{r1}(i8), t.12.1{r1}(u8)
        ; add row.4{r1}, 3
        add cl, 3
        ; and t.14.1{r0}, 3
        and al, 3
        ; cast t.13.1{r0}(i8), t.14.1{r0}(u8)
        ; add column.1{r0}, 28
        add al, 28
        ; cast t.15.1{r1}(i16), row.4{r1}(i8)
        movsx cx, cl
        ; cast t.16.1{r2}(i16), column.1{r0}(i8)
        movsx dx, al
        ; call _setCursor@i16@i16[t.15.1{r1}, t.16.1{r2}]
        call _setCursor@i16@i16
        ; addrof a.18.1{r0}, nextPiece
        lea rax, [var_6]
        ; load t.19.1{r0}, [a.18.1{r0}]
        mov al, [rax]
        ; move t.17.1{r1}, t.19.1{r0}
        mov cl, al
        ; add t.17.1{r1}, 1
        add cl, 1
        ; call _printCell@u8[t.17.1{r1}]
        call _printCell@u8
        ; move index.3{r0}, index.2{r6}
        mov al, bl
        ; add index.3{r0}, 1
        add al, 1
        ; move index.2{r6}, index.3{r0}
        mov bl, al
for_31:
        ; branch index.2{r6} lt 4: for_31_body
        cmp bl, 4
        jb for_31_body
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop rbx
        ret

        ; u8 _decimalDigits@i16
        ;   rsp+16: arg value
_decimalDigits@i16:
        sub rsp, 8
        ; const digits.1{r0}, 1
        mov al, 1
        ; 174:2 while value >= 10
        ; move value.1{r3}, value{r1}
        mov r8w, cx
        ; move digits.2{r4}, digits.1{r0}
        mov r9b, al
        jmp while_32
while_32_body:
        ; move value.2{r0}, value.2{r3}
        mov ax, r8w
        ; div value.2{r0}, 10
        movsx rax, ax
        cqo
        mov rcx, 10
        idiv rcx
        ; move value.2{r3}, value.2{r0}
        mov r8w, ax
        ; move digits.3{r0}, digits.2{r4}
        mov al, r9b
        ; add digits.3{r0}, 1
        add al, 1
        ; move digits.2{r4}, digits.3{r0}
        mov r9b, al
while_32:
        ; branch value.1{r3} gteq 10: while_32_body
        cmp r8w, 10
        jge while_32_body
        ; 178:9 return digits
        ; move digits.2{r0}, digits.2{r4}
        mov al, r9b
        add rsp, 8
        ret

        ; void _redraw
_redraw:
        sub rsp, 8
        sub rsp, 32
        ; call _drawBoard[]
        call _drawBoard
        ; call _drawActive[]
        call _drawActive
        add rsp, 32
        add rsp, 8
        ret

        ; void _rememberDrawnActive
_rememberDrawnActive:
        sub rsp, 8
        ; addrof a.1.1{r0}, pieceX
        lea rax, [var_8]
        ; load t.0.1{r0}, [a.1.1{r0}]
        mov al, [rax]
        ; addrof a.2.1{r1}, drawnX
        lea rcx, [var_16]
        ; store [a.2.1{r1}], t.0.1{r0}
        mov [rcx], al
        ; addrof a.4.1{r0}, pieceY
        lea rax, [var_9]
        ; load t.3.1{r0}, [a.4.1{r0}]
        mov al, [rax]
        ; addrof a.5.1{r1}, drawnY
        lea rcx, [var_17]
        ; store [a.5.1{r1}], t.3.1{r0}
        mov [rcx], al
        ; addrof a.7.1{r0}, currentRotation
        lea rax, [var_7]
        ; load t.6.1{r0}, [a.7.1{r0}]
        mov al, [rax]
        ; addrof a.8.1{r1}, drawnRotation
        lea rcx, [var_18]
        ; store [a.8.1{r1}], t.6.1{r0}
        mov [rcx], al
        ; addrof a.10.1{r0}, currentPiece
        lea rax, [var_5]
        ; load t.9.1{r0}, [a.10.1{r0}]
        mov al, [rax]
        ; addrof a.11.1{r1}, drawnPiece
        lea rcx, [var_19]
        ; store [a.11.1{r1}], t.9.1{r0}
        mov [rcx], al
        ; const t.12.1{r0}, 1
        mov al, 1
        ; addrof a.13.1{r1}, drawnValid
        lea rcx, [var_20]
        ; store [a.13.1{r1}], t.12.1{r0}
        mov [rcx], al
        add rsp, 8
        ret

        ; void _redrawActive
        ;   rsp+48: var row.1
        ;   rsp+49: var column.1
_redrawActive:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; 195:2 if !drawnValid || boardDirty
        ; addrof a.4.1{r0}, drawnValid
        lea rax, [var_20]
        ; load t.5.1{r0}, [a.4.1{r0}]
        mov al, [rax]
        ; branch t.5.1{r0} equals 0: if_33_then
        cmp al, 0
        je if_33_then
        ; addrof a.6.1{r0}, boardDirty
        lea rax, [var_21]
        ; load t.7.1{r0}, [a.6.1{r0}]
        mov al, [rax]
        ; branch t.7.1{r0} notequals 0: if_33_then
        cmp al, 0
        jne if_33_then
        ; const index.1{r0}, 0
        mov al, 0
        ; 201:3 for index < 4
        ; move index.2{r6}, index.1{r0}
        mov bl, al
        jmp for_35
for_35_body:
        ; addrof a.10.1{r0}, drawnPiece
        lea rax, [var_19]
        ; load t.11.1{r1}, [a.10.1{r0}]
        mov cl, [rax]
        ; addrof a.12.1{r0}, drawnRotation
        lea rax, [var_18]
        ; load t.13.1{r2}, [a.12.1{r0}]
        mov dl, [rax]
        ; move index.2{r3}, index.2{r6}
        mov r8b, bl
        ; call cell.1{r0} = _shapeCell@u8@u8@u8[t.11.1{r1}, t.13.1{r2}, index.2{r3}] -> u8
        call _shapeCell@u8@u8@u8
        ; addrof a.14.1{r1}, drawnY
        lea rcx, [var_17]
        ; load t.15.1{r1}, [a.14.1{r1}]
        mov cl, [rcx]
        ; move t.17.1{r2}, cell.1{r0}
        mov dl, al
        ; shiftright t.17.1{r2}, 2
        shr dl, 2
        ; cast t.16.1{r2}(i8), t.17.1{r2}(u8)
        ; move row.1{r3}, t.15.1{r1}
        mov r8b, cl
        ; add row.1{r3}, t.16.1{r2}
        add r8b, dl
        ; addrof a.18.1{r1}, drawnX
        lea rcx, [var_16]
        ; load t.19.1{r1}, [a.18.1{r1}]
        mov cl, [rcx]
        ; and t.21.1{r0}, 3
        and al, 3
        ; cast t.20.1{r0}(i8), t.21.1{r0}(u8)
        ; move column.1{r4}, t.19.1{r1}
        mov r9b, cl
        ; add column.1{r4}, t.20.1{r0}
        add r9b, al
        ; 205:4 if _visibleCell@i8@i8([ExprVarAccess[varName=row, index=2, scope=function, type=i8, varIsArray=false, location=205:19], ExprVarAccess[varName=column, index=3, scope=function, type=i8, varIsArray=false, location=205:24]])
        ; move row.1{r1}, row.1{r3}
        mov cl, r8b
        ; addrof memVarAddr{r7}, row.1
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], row.1{r3}
        mov [r12], r8b
        ; move column.1{r2}, column.1{r4}
        mov dl, r9b
        ; addrof memVarAddr{r7}, column.1
        lea r12, [rsp+49]
        ; store [memVarAddr{r7}], column.1{r4}
        mov [r12], r9b
        ; call t.22.1{r0} = _visibleCell@i8@i8[row.1{r1}, column.1{r2}] -> bool
        call _visibleCell@i8@i8
        ; branch t.22.1{r0} equals 0: for_35_continue
        cmp al, 0
        je for_35_continue
        ; addrof memVarAddr{r7}, row.1
        lea r12, [rsp+48]
        ; load row.1{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; move t.24.1{r0}, row.1{r1}
        mov al, cl
        ; add t.24.1{r0}, 3
        add al, 3
        ; cast t.23.1{r1}(i16), t.24.1{r0}(i8)
        movsx cx, al
        ; addrof memVarAddr{r7}, column.1
        lea r12, [rsp+49]
        ; load column.1{r2}, [memVarAddr{r7}]
        mov dl, [r12]
        ; move t.27.1{r0}, column.1{r2}
        mov al, dl
        ; add t.27.1{r0}, 14
        add al, 14
        ; add t.26.1{r0}, 1
        add al, 1
        ; cast t.25.1{r2}(i16), t.26.1{r0}(i8)
        movsx dx, al
        ; call _setCursor@i16@i16[t.23.1{r1}, t.25.1{r2}]
        call _setCursor@i16@i16
        ; addrof memVarAddr{r7}, row.1
        lea r12, [rsp+48]
        ; load row.1{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; cast t.33.1{r0}(u8), row.1{r1}(i8)
        mov al, cl
        ; mul t.32.1{r0}, 10
        movsx rax, al
        imul  rax, 10
        ; addrof memVarAddr{r7}, column.1
        lea r12, [rsp+49]
        ; load column.1{r2}, [memVarAddr{r7}]
        mov dl, [r12]
        ; cast t.34.1{r1}(u8), column.1{r2}(i8)
        mov cl, dl
        ; add t.31.1{r0}, t.34.1{r1}
        add al, cl
        ; cast t.30.1{r0}(i64), t.31.1{r0}(u8)
        movzx rax, al
        ; addrof t.29.1{r1}, board
        lea rcx, [var_3]
        ; add t.29.2{r1}, t.30.1{r0}
        add rcx, rax
        ; load t.28.1{r1}, [t.29.2{r1}]
        mov cl, [rcx]
        ; call _printCell@u8[t.28.1{r1}]
        call _printCell@u8
for_35_continue:
        ; move index.4{r0}, index.2{r6}
        mov al, bl
        ; add index.4{r0}, 1
        add al, 1
        ; move index.2{r6}, index.4{r0}
        mov bl, al
for_35:
        ; branch index.2{r6} lt 4: for_35_body
        cmp bl, 4
        jb for_35_body
        ; call _drawActive[]
        call _drawActive
        jmp if_33_end
if_33_then:
        ; call _redraw[]
        call _redraw
        ; const t.8.1{r0}, 0
        mov al, 0
        ; addrof a.9.1{r1}, boardDirty
        lea rcx, [var_21]
        ; store [a.9.1{r1}], t.8.1{r0}
        mov [rcx], al
if_33_end:
        ; call _rememberDrawnActive[]
        call _rememberDrawnActive
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; void _drawRightAligned@i16@@u8@u8@i16
        ;   rsp+64: arg row
        ;   rsp+72: arg label
        ;   rsp+80: arg labelLength
        ;   rsp+88: arg value
_drawRightAligned@i16@@u8@u8@i16:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; move row{r6}, row{r1}
        mov bx, cx
        ; addrof memVarAddr{r7}, label
        lea r12, [rsp+72]
        ; store [memVarAddr{r7}], label{r2}
        mov [r12], rdx
        ; addrof memVarAddr{r7}, labelLength
        lea r12, [rsp+80]
        ; store [memVarAddr{r7}], labelLength{r3}
        mov [r12], r8b
        ; move value{r1}, value{r4}
        mov cx, r9w
        ; addrof memVarAddr{r7}, value
        lea r12, [rsp+88]
        ; store [memVarAddr{r7}], value{r4}
        mov [r12], r9w
        ; call t.5.1{r0} = _decimalDigits@i16[value{r1}] -> u8
        call _decimalDigits@i16
        ; addrof memVarAddr{r7}, labelLength
        lea r12, [rsp+80]
        ; load labelLength{r3}, [memVarAddr{r7}]
        mov r8b, [r12]
        ; move length.1{r1}, labelLength{r3}
        mov cl, r8b
        ; add length.1{r1}, t.5.1{r0}
        add cl, al
        ; const t.8.1{r0}, 40
        mov al, 40
        ; sub t.7.1{r0}, length.1{r1}
        sub al, cl
        ; cast t.6.1{r2}(i16), t.7.1{r0}(u8)
        movzx dx, al
        ; move row{r1}, row{r6}
        mov cx, bx
        ; call _setCursor@i16@i16[row{r1}, t.6.1{r2}]
        call _setCursor@i16@i16
        ; addrof memVarAddr{r7}, label
        lea r12, [rsp+72]
        ; load label{r2}, [memVarAddr{r7}]
        mov rdx, [r12]
        ; move label{r1}, label{r2}
        mov rcx, rdx
        ; call _printString@@u8[label{r1}]
        call _printString@@u8
        ; addrof memVarAddr{r7}, value
        lea r12, [rsp+88]
        ; load value{r4}, [memVarAddr{r7}]
        mov r9w, [r12]
        ; move value{r1}, value{r4}
        mov cx, r9w
        ; call _printUint@i16[value{r1}]
        call _printUint@i16
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; void _drawScore
        ;   rsp+48: var column.2
_drawScore:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; const arg.0.0{r1}, 0
        mov cx, 0
        ; const arg.0.1{r2}, 14
        mov dx, 14
        ; call _setCursor@i16@i16[arg.0.0{r1}, arg.0.1{r2}]
        call _setCursor@i16@i16
        ; const t.2.1{r1}, [string-4]
        lea rcx, [string_4]
        ; call _printString@@u8[t.2.1{r1}]
        call _printString@@u8
        ; const row.1{r0}, 0
        mov al, 0
        ; 225:2 for row < 2
        ; move row.2{r6}, row.1{r0}
        mov bl, al
        jmp for_37
for_37_body:
        ; const column.1{r0}, 20
        mov al, 20
        ; 226:3 for column < 40
        jmp for_38
for_38_body:
        ; cast t.3.1{r1}(i16), row.2{r6}(u8)
        movzx cx, bl
        ; cast t.4.1{r2}(i16), column.2{r0}(u8)
        movzx dx, al
        ; addrof memVarAddr{r7}, column.2
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], column.2{r0}
        mov [r12], al
        ; call _setCursor@i16@i16[t.3.1{r1}, t.4.1{r2}]
        call _setCursor@i16@i16
        ; const arg.3.0{r1}, 32
        mov cl, 32
        ; call _printChar@u8[arg.3.0{r1}]
        call _printChar@u8
        ; load column.2{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; add column.3{r0}, 1
        add al, 1
for_38:
        ; branch column.2{r0} lt 40: for_38_body
        cmp al, 40
        jb for_38_body
        ; move row.4{r0}, row.2{r6}
        mov al, bl
        ; add row.4{r0}, 1
        add al, 1
        ; move row.2{r6}, row.4{r0}
        mov bl, al
for_37:
        ; branch row.2{r6} lt 2: for_37_body
        cmp bl, 2
        jb for_37_body
        ; const t.5.1{r2}, [string-5]
        lea rdx, [string_5]
        ; addrof a.6.1{r0}, score
        lea rax, [var_10]
        ; load t.7.1{r4}, [a.6.1{r0}]
        mov r9w, [rax]
        ; const arg.4.0{r1}, 0
        mov cx, 0
        ; const arg.4.2{r3}, 7
        mov r8b, 7
        ; call _drawRightAligned@i16@@u8@u8@i16[arg.4.0{r1}, t.5.1{r2}, arg.4.2{r3}, t.7.1{r4}]
        call _drawRightAligned@i16@@u8@u8@i16
        ; const t.8.1{r2}, [string-6]
        lea rdx, [string_6]
        ; addrof a.9.1{r0}, highscore
        lea rax, [var_11]
        ; load t.10.1{r4}, [a.9.1{r0}]
        mov r9w, [rax]
        ; const arg.5.0{r1}, 1
        mov cx, 1
        ; const arg.5.2{r3}, 11
        mov r8b, 11
        ; call _drawRightAligned@i16@@u8@u8@i16[arg.5.0{r1}, t.8.1{r2}, arg.5.2{r3}, t.10.1{r4}]
        call _drawRightAligned@i16@@u8@u8@i16
        ; const t.11.1{r0}, 0
        mov al, 0
        ; addrof a.12.1{r1}, scoreDirty
        lea rcx, [var_22]
        ; store [a.12.1{r1}], t.11.1{r0}
        mov [rcx], al
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; void _drawStatus
_drawStatus:
        sub rsp, 8
        sub rsp, 32
        ; const arg.0.0{r1}, 20
        mov cx, 20
        ; call _clearScreenRow@i16[arg.0.0{r1}]
        call _clearScreenRow@i16
        ; const arg.1.0{r1}, 20
        mov cx, 20
        ; const arg.1.1{r2}, 0
        mov dx, 0
        ; call _setCursor@i16@i16[arg.1.0{r1}, arg.1.1{r2}]
        call _setCursor@i16@i16
        ; 239:2 if gameOver
        ; addrof a.0.1{r0}, gameOver
        lea rax, [var_14]
        ; load t.1.1{r0}, [a.0.1{r0}]
        mov al, [rax]
        ; branch t.1.1{r0} notequals 0: if_39_then
        cmp al, 0
        jne if_39_then
        ; 242:7 if paused
        ; addrof a.3.1{r0}, paused
        lea rax, [var_15]
        ; load t.4.1{r0}, [a.3.1{r0}]
        mov al, [rax]
        ; branch t.4.1{r0} equals 0: if_40_else, if_40_then
        cmp al, 0
        je if_40_else
        jmp if_40_then
if_39_then:
        ; const t.2.1{r1}, [string-7]
        lea rcx, [string_7]
        ; call _printString@@u8[t.2.1{r1}]
        call _printString@@u8
        jmp if_39_end
if_40_else:
        ; const t.6.1{r1}, [string-9]
        lea rcx, [string_9]
        ; call _printString@@u8[t.6.1{r1}]
        call _printString@@u8
        ; addrof a.7.1{r0}, level
        lea rax, [var_12]
        ; load t.8.1{r1}, [a.7.1{r0}]
        mov cx, [rax]
        ; call _printUint@i16[t.8.1{r1}]
        call _printUint@i16
        jmp if_39_end
if_40_then:
        ; const t.5.1{r1}, [string-8]
        lea rcx, [string_8]
        ; call _printString@@u8[t.5.1{r1}]
        call _printString@@u8
if_39_end:
        ; const t.9.1{r0}, 0
        mov al, 0
        ; addrof a.10.1{r1}, statusDirty
        lea rcx, [var_23]
        ; store [a.10.1{r1}], t.9.1{r0}
        mov [rcx], al
        add rsp, 32
        add rsp, 8
        ret

        ; u8 _clearLines
        ;   rsp+16: var row.2
_clearLines:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        ; const cleared.1{r0}, 0
        mov al, 0
        ; const width.1{r1}, 10
        mov cl, 10
        ; const row.1{r2}, 15
        mov dl, 15
        ; 256:2 while row >= 0
        jmp while_41
while_41_body:
        ; const full.1{r3}, 1
        mov r8b, 1
        ; const column.1{r4}, 0
        mov r9b, 0
        ; 258:3 for column < width
        jmp for_42
for_42_body:
        ; 259:4 if [...] == 0
        ; cast t.13.1{r5}(u8), row.2{r2}(i8)
        mov r10b, dl
        ; mul t.12.1{r5}, 10
        movsx r10, r10b
        imul  r10, 10
        ; cast t.14.1{r6}(u8), column.2{r4}(i8)
        mov bl, r9b
        ; add t.11.1{r5}, t.14.1{r6}
        add r10b, bl
        ; cast t.10.1{r5}(i64), t.11.1{r5}(u8)
        movzx r10, r10b
        ; addrof t.9.1{r6}, board
        lea rbx, [var_3]
        ; add t.9.2{r6}, t.10.1{r5}
        add rbx, r10
        ; load t.8.1{r5}, [t.9.2{r6}]
        mov r10b, [rbx]
        ; branch t.8.1{r5} equals 0: if_43_then
        cmp r10b, 0
        je if_43_then
        ; add column.3{r4}, 1
        add r9b, 1
for_42:
        ; branch column.2{r4} gteq width.1{r1}: for_42_break, for_42_body
        cmp r9b, cl
        jge for_42_break
        jmp for_42_body
if_43_then:
        ; const full.4{r3}, 0
        mov r8b, 0
for_42_break:
        ; branch full.3{r3} equals 0: if_44_end
        cmp r8b, 0
        je if_44_end
        ; move target.1{r3}, row.2{r2}
        mov r8b, dl
        ; 266:4 while target > 0
        ; addrof memVarAddr{r7}, row.2
        lea r12, [rsp+16]
        ; store [memVarAddr{r7}], row.2{r2}
        mov [r12], dl
        jmp while_45
while_45_body:
        ; addrof memVarAddr{r7}, row.2
        lea r12, [rsp+16]
        ; load row.2{r2}, [memVarAddr{r7}]
        mov dl, [r12]
        ; const column.6{r4}, 0
        mov r9b, 0
        ; 267:5 for column < width
        jmp for_46
for_46_body:
        ; addrof memVarAddr{r7}, row.2
        lea r12, [rsp+16]
        ; move t.21.1{r5}, target.2{r3}
        mov r10b, r8b
        ; sub t.21.1{r5}, 1
        sub r10b, 1
        ; cast t.20.1{r5}(u8), t.21.1{r5}(i8)
        ; mul t.19.1{r5}, 10
        movsx r10, r10b
        imul  r10, 10
        ; cast t.22.1{r6}(u8), column.7{r4}(i8)
        mov bl, r9b
        ; add t.18.1{r5}, t.22.1{r6}
        add r10b, bl
        ; cast t.17.1{r5}(i64), t.18.1{r5}(u8)
        movzx r10, r10b
        ; addrof t.16.1{r6}, board
        lea rbx, [var_3]
        ; add t.16.2{r6}, t.17.1{r5}
        add rbx, r10
        ; load t.15.1{r5}, [t.16.2{r6}]
        mov r10b, [rbx]
        ; cast t.27.1{r6}(u8), target.2{r3}(i8)
        mov bl, r8b
        ; mul t.26.1{r6}, 10
        movsx rbx, bl
        imul  rbx, 10
        ; cast t.28.1{r2}(u8), column.7{r4}(i8)
        mov dl, r9b
        ; add t.25.1{r6}, t.28.1{r2}
        add bl, dl
        ; cast t.24.1{r2}(i64), t.25.1{r6}(u8)
        movzx rdx, bl
        ; addrof t.23.1{r6}, board
        lea rbx, [var_3]
        ; add t.23.2{r6}, t.24.1{r2}
        add rbx, rdx
        ; store [t.23.2{r6}], t.15.1{r5}
        mov [rbx], r10b
        ; move column.9{r2}, column.7{r4}
        mov dl, r9b
        ; add column.9{r2}, 1
        add dl, 1
        ; move column.7{r4}, column.9{r2}
        mov r9b, dl
for_46:
        ; branch column.7{r4} lt width.1{r1}: for_46_body
        cmp r9b, cl
        jl for_46_body
        ; move target.4{r2}, target.2{r3}
        mov dl, r8b
        ; sub target.4{r2}, 1
        sub dl, 1
        ; move target.2{r3}, target.4{r2}
        mov r8b, dl
while_45:
        ; branch target.2{r3} gt 0: while_45_body
        cmp r8b, 0
        jg while_45_body
        ; const column.4{r2}, 0
        mov dl, 0
        ; 272:4 for column < width
        jmp for_47
for_47_body:
        ; const t.29.1{r3}, 0
        mov r8b, 0
        ; cast t.32.1{r4}(u8), column.5{r2}(i8)
        mov r9b, dl
        ; cast t.31.1{r4}(i64), t.32.1{r4}(u8)
        movzx r9, r9b
        ; addrof t.30.1{r5}, board
        lea r10, [var_3]
        ; add t.30.2{r5}, t.31.1{r4}
        add r10, r9
        ; store [t.30.2{r5}], t.29.1{r3}
        mov [r10], r8b
        ; add column.8{r2}, 1
        add dl, 1
for_47:
        ; branch column.5{r2} lt width.1{r1}: for_47_body
        cmp dl, cl
        jl for_47_body
        ; add cleared.9{r0}, 1
        add al, 1
        ; addrof memVarAddr{r7}, row.2
        lea r12, [rsp+16]
        ; load row.2{r2}, [memVarAddr{r7}]
        mov dl, [r12]
        ; add row.10{r2}, 1
        add dl, 1
if_44_end:
        ; sub row.7{r2}, 1
        sub dl, 1
while_41:
        ; branch row.2{r2} gteq 0: while_41_body
        cmp dl, 0
        jge while_41_body
        ; 281:9 return cleared
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; u8 _randomPiece
_randomPiece:
        sub rsp, 8
        sub rsp, 32
        ; 285:48 return (u8)
        ; call t.2.1{r0} = _random16[] -> i16
        call _random16
        ; mod t.1.1{r2}, t.1.1{r0}, 7
        movsx rax, ax
        cqo
        mov rcx, 7
        idiv rcx
        ; move t.1.1{r3}, t.1.1{r2}
        mov r8w, dx
        ; cast t.0.1{r0}(u8), t.1.1{r3}(i16)
        mov al, r8b
        add rsp, 32
        add rsp, 8
        ret

        ; void _spawnPiece
_spawnPiece:
        sub rsp, 8
        sub rsp, 32
        ; addrof a.1.1{r0}, nextPiece
        lea rax, [var_6]
        ; load t.0.1{r0}, [a.1.1{r0}]
        mov al, [rax]
        ; addrof a.2.1{r1}, currentPiece
        lea rcx, [var_5]
        ; store [a.2.1{r1}], t.0.1{r0}
        mov [rcx], al
        ; call t.3.1{r0} = _randomPiece[] -> u8
        call _randomPiece
        ; addrof a.4.1{r1}, nextPiece
        lea rcx, [var_6]
        ; store [a.4.1{r1}], t.3.1{r0}
        mov [rcx], al
        ; const t.5.1{r0}, 0
        mov al, 0
        ; addrof a.6.1{r1}, currentRotation
        lea rcx, [var_7]
        ; store [a.6.1{r1}], t.5.1{r0}
        mov [rcx], al
        ; const t.7.1{r0}, 3
        mov al, 3
        ; addrof a.8.1{r1}, pieceX
        lea rcx, [var_8]
        ; store [a.8.1{r1}], t.7.1{r0}
        mov [rcx], al
        ; const t.9.1{r0}, 0
        mov al, 0
        ; addrof a.10.1{r1}, pieceY
        lea rcx, [var_9]
        ; store [a.10.1{r1}], t.9.1{r0}
        mov [rcx], al
        ; 294:2 if !_canPlace@u8@u8@i8@i8([ExprVarAccess[varName=currentPiece, index=5, scope=global, type=u8, varIsArray=false, location=294:15], ExprVarAccess[varName=currentRotation, index=7, scope=global, type=u8, varIsArray=false, location=294:29], ExprVarAccess[varName=pieceX, index=8, scope=global, type=i8, varIsArray=false, location=294:46], ExprVarAccess[varName=pieceY, index=9, scope=global, type=i8, varIsArray=false, location=294:54]])
        ; addrof a.12.1{r0}, currentPiece
        lea rax, [var_5]
        ; load t.13.1{r1}, [a.12.1{r0}]
        mov cl, [rax]
        ; addrof a.14.1{r0}, currentRotation
        lea rax, [var_7]
        ; load t.15.1{r2}, [a.14.1{r0}]
        mov dl, [rax]
        ; addrof a.16.1{r0}, pieceX
        lea rax, [var_8]
        ; load t.17.1{r3}, [a.16.1{r0}]
        mov r8b, [rax]
        ; addrof a.18.1{r0}, pieceY
        lea rax, [var_9]
        ; load t.19.1{r4}, [a.18.1{r0}]
        mov r9b, [rax]
        ; call t.11.1{r0} = _canPlace@u8@u8@i8@i8[t.13.1{r1}, t.15.1{r2}, t.17.1{r3}, t.19.1{r4}] -> bool
        call _canPlace@u8@u8@i8@i8
        ; branch t.11.1{r0} notequals 0: if_48_end
        cmp al, 0
        jne if_48_end
        ; const t.20.1{r0}, 1
        mov al, 1
        ; addrof a.21.1{r1}, gameOver
        lea rcx, [var_14]
        ; store [a.21.1{r1}], t.20.1{r0}
        mov [rcx], al
        ; addrof a.23.1{r1}, statusDirty
        lea rcx, [var_23]
        ; store [a.23.1{r1}], t.22.1{r0}
        mov [rcx], al
if_48_end:
        ; call _drawNext[]
        call _drawNext
        add rsp, 32
        add rsp, 8
        ret

        ; void _lockActive
        ;   rsp+48: var row.1
        ;   rsp+49: var column.1
_lockActive:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; const t.6.1{r0}, 1
        mov al, 1
        ; addrof a.7.1{r1}, boardDirty
        lea rcx, [var_21]
        ; store [a.7.1{r1}], t.6.1{r0}
        mov [rcx], al
        ; addrof a.9.1{r0}, score
        lea rax, [var_10]
        ; load t.10.1{r0}, [a.9.1{r0}]
        mov ax, [rax]
        ; add t.8.1{r0}, 1
        add ax, 1
        ; addrof a.11.1{r1}, score
        lea rcx, [var_10]
        ; store [a.11.1{r1}], t.8.1{r0}
        mov [rcx], ax
        ; const t.12.1{r0}, 1
        mov al, 1
        ; addrof a.13.1{r1}, scoreDirty
        lea rcx, [var_22]
        ; store [a.13.1{r1}], t.12.1{r0}
        mov [rcx], al
        ; const index.1{r0}, 0
        mov al, 0
        ; 306:2 for index < 4
        ; move index.2{r6}, index.1{r0}
        mov bl, al
        jmp for_49
for_49_body:
        ; addrof a.14.1{r0}, currentPiece
        lea rax, [var_5]
        ; load t.15.1{r1}, [a.14.1{r0}]
        mov cl, [rax]
        ; addrof a.16.1{r0}, currentRotation
        lea rax, [var_7]
        ; load t.17.1{r2}, [a.16.1{r0}]
        mov dl, [rax]
        ; move index.2{r3}, index.2{r6}
        mov r8b, bl
        ; call cell.1{r0} = _shapeCell@u8@u8@u8[t.15.1{r1}, t.17.1{r2}, index.2{r3}] -> u8
        call _shapeCell@u8@u8@u8
        ; addrof a.18.1{r1}, pieceY
        lea rcx, [var_9]
        ; load t.19.1{r1}, [a.18.1{r1}]
        mov cl, [rcx]
        ; move t.21.1{r2}, cell.1{r0}
        mov dl, al
        ; shiftright t.21.1{r2}, 2
        shr dl, 2
        ; cast t.20.1{r2}(i8), t.21.1{r2}(u8)
        ; move row.1{r3}, t.19.1{r1}
        mov r8b, cl
        ; add row.1{r3}, t.20.1{r2}
        add r8b, dl
        ; addrof a.22.1{r1}, pieceX
        lea rcx, [var_8]
        ; load t.23.1{r1}, [a.22.1{r1}]
        mov cl, [rcx]
        ; and t.25.1{r0}, 3
        and al, 3
        ; cast t.24.1{r0}(i8), t.25.1{r0}(u8)
        ; move column.1{r4}, t.23.1{r1}
        mov r9b, cl
        ; add column.1{r4}, t.24.1{r0}
        add r9b, al
        ; 310:3 if _visibleCell@i8@i8([ExprVarAccess[varName=row, index=2, scope=function, type=i8, varIsArray=false, location=310:18], ExprVarAccess[varName=column, index=3, scope=function, type=i8, varIsArray=false, location=310:23]])
        ; move row.1{r1}, row.1{r3}
        mov cl, r8b
        ; addrof memVarAddr{r7}, row.1
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], row.1{r3}
        mov [r12], r8b
        ; move column.1{r2}, column.1{r4}
        mov dl, r9b
        ; addrof memVarAddr{r7}, column.1
        lea r12, [rsp+49]
        ; store [memVarAddr{r7}], column.1{r4}
        mov [r12], r9b
        ; call t.26.1{r0} = _visibleCell@i8@i8[row.1{r1}, column.1{r2}] -> bool
        call _visibleCell@i8@i8
        ; branch t.26.1{r0} equals 0: for_49_continue
        cmp al, 0
        je for_49_continue
        ; addrof a.28.1{r0}, currentPiece
        lea rax, [var_5]
        ; load t.29.1{r0}, [a.28.1{r0}]
        mov al, [rax]
        ; add t.27.1{r0}, 1
        add al, 1
        ; addrof memVarAddr{r7}, row.1
        lea r12, [rsp+48]
        ; load row.1{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; cast t.34.1{r1}(u8), row.1{r1}(i8)
        ; mul t.33.1{r1}, 10
        movsx rcx, cl
        imul  rcx, 10
        ; addrof memVarAddr{r7}, column.1
        lea r12, [rsp+49]
        ; load column.1{r2}, [memVarAddr{r7}]
        mov dl, [r12]
        ; cast t.35.1{r2}(u8), column.1{r2}(i8)
        ; add t.32.1{r1}, t.35.1{r2}
        add cl, dl
        ; cast t.31.1{r1}(i64), t.32.1{r1}(u8)
        movzx rcx, cl
        ; addrof t.30.1{r2}, board
        lea rdx, [var_3]
        ; add t.30.2{r2}, t.31.1{r1}
        add rdx, rcx
        ; store [t.30.2{r2}], t.27.1{r0}
        mov [rdx], al
for_49_continue:
        ; move index.4{r0}, index.2{r6}
        mov al, bl
        ; add index.4{r0}, 1
        add al, 1
        ; move index.2{r6}, index.4{r0}
        mov bl, al
for_49:
        ; branch index.2{r6} lt 4: for_49_body
        cmp bl, 4
        jb for_49_body
        ; call cleared.1{r0} = _clearLines[] -> u8
        call _clearLines
        ; 316:2 if cleared == 1
        ; branch cleared.1{r0} equals 1: if_51_then
        cmp al, 1
        je if_51_then
        ; branch cleared.1{r0} notequals 2: if_52_else, if_52_then
        cmp al, 2
        jne if_52_else
        jmp if_52_then
if_51_then:
        ; addrof a.37.1{r1}, score
        lea rcx, [var_10]
        ; load t.38.1{r1}, [a.37.1{r1}]
        mov cx, [rcx]
        ; add t.36.1{r1}, 100
        add cx, 100
        ; addrof a.39.1{r2}, score
        lea rdx, [var_10]
        ; store [a.39.1{r2}], t.36.1{r1}
        mov [rdx], cx
        jmp if_51_end
if_52_else:
        ; branch cleared.1{r0} notequals 3: if_53_else, if_53_then
        cmp al, 3
        jne if_53_else
        jmp if_53_then
if_52_then:
        ; addrof a.41.1{r1}, score
        lea rcx, [var_10]
        ; load t.42.1{r1}, [a.41.1{r1}]
        mov cx, [rcx]
        ; add t.40.1{r1}, 300
        add cx, 300
        ; addrof a.43.1{r2}, score
        lea rdx, [var_10]
        ; store [a.43.1{r2}], t.40.1{r1}
        mov [rdx], cx
        jmp if_51_end
if_53_else:
        ; branch cleared.1{r0} notequals 4: if_51_end, if_54_then
        cmp al, 4
        jne if_51_end
        jmp if_54_then
if_53_then:
        ; addrof a.45.1{r1}, score
        lea rcx, [var_10]
        ; load t.46.1{r1}, [a.45.1{r1}]
        mov cx, [rcx]
        ; add t.44.1{r1}, 500
        add cx, 500
        ; addrof a.47.1{r2}, score
        lea rdx, [var_10]
        ; store [a.47.1{r2}], t.44.1{r1}
        mov [rdx], cx
        jmp if_51_end
if_54_then:
        ; addrof a.49.1{r1}, score
        lea rcx, [var_10]
        ; load t.50.1{r1}, [a.49.1{r1}]
        mov cx, [rcx]
        ; add t.48.1{r1}, 800
        add cx, 800
        ; addrof a.51.1{r2}, score
        lea rdx, [var_10]
        ; store [a.51.1{r2}], t.48.1{r1}
        mov [rdx], cx
if_51_end:
        ; branch cleared.1{r0} lteq 0: if_55_end
        cmp al, 0
        jbe if_55_end
        ; addrof a.53.1{r1}, linesCleared
        lea rcx, [var_13]
        ; load t.54.1{r1}, [a.53.1{r1}]
        mov cx, [rcx]
        ; cast t.55.1{r0}(i16), cleared.1{r0}(u8)
        movzx ax, al
        ; add t.52.1{r1}, t.55.1{r0}
        add cx, ax
        ; addrof a.56.1{r0}, linesCleared
        lea rax, [var_13]
        ; store [a.56.1{r0}], t.52.1{r1}
        mov [rax], cx
        ; move t.59.1{r0}, t.59.1{r1}
        mov ax, cx
        ; div t.57.1{r0}, 10
        movsx rax, ax
        cqo
        mov rcx, 10
        idiv rcx
        ; move t.57.1{r3}, t.57.1{r0}
        mov r8w, ax
        ; add newLevel.1{r0}, 1
        add ax, 1
        ; 331:3 if newLevel > level
        ; addrof a.60.1{r1}, level
        lea rcx, [var_12]
        ; load t.61.1{r1}, [a.60.1{r1}]
        mov cx, [rcx]
        ; branch newLevel.1{r0} lteq t.61.1{r1}: if_55_end
        cmp ax, cx
        jle if_55_end
        ; addrof a.63.1{r1}, level
        lea rcx, [var_12]
        ; store [a.63.1{r1}], t.62.1{r0}
        mov [rcx], ax
        ; const t.64.1{r0}, 1
        mov al, 1
        ; addrof a.65.1{r1}, statusDirty
        lea rcx, [var_23]
        ; store [a.65.1{r1}], t.64.1{r0}
        mov [rcx], al
if_55_end:
        ; 336:2 if score > highscore
        ; addrof a.66.1{r0}, score
        lea rax, [var_10]
        ; load t.67.1{r0}, [a.66.1{r0}]
        mov ax, [rax]
        ; addrof a.68.1{r1}, highscore
        lea rcx, [var_11]
        ; load t.69.1{r1}, [a.68.1{r1}]
        mov cx, [rcx]
        ; branch t.67.1{r0} lteq t.69.1{r1}: if_57_end
        cmp ax, cx
        jle if_57_end
        ; addrof a.71.1{r0}, score
        lea rax, [var_10]
        ; load t.70.1{r0}, [a.71.1{r0}]
        mov ax, [rax]
        ; addrof a.72.1{r1}, highscore
        lea rcx, [var_11]
        ; store [a.72.1{r1}], t.70.1{r0}
        mov [rcx], ax
if_57_end:
        ; call _spawnPiece[]
        call _spawnPiece
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; bool _tryMove@bool
        ;   rsp+48: arg move
_tryMove@bool:
        ; save clobbered non-volatile registers
        push rbx
        sub rsp, 32
        ; addrof a.2.1{r0}, pieceX
        lea rax, [var_8]
        ; load x.1{r0}, [a.2.1{r0}]
        mov al, [rax]
        ; 347:2 if move
        ; branch move{r1} notequals 0: if_58_then
        cmp cl, 0
        jne if_58_then
        ; add x.2{r0}, 1
        add al, 1
        ; move x.3{r6}, x.2{r0}
        mov bl, al
        jmp if_58_end
if_58_then:
        ; sub x.4{r0}, 1
        sub al, 1
        ; move x.3{r6}, x.4{r0}
        mov bl, al
if_58_end:
        ; 353:2 if !_canPlace@u8@u8@i8@i8([ExprVarAccess[varName=currentPiece, index=5, scope=global, type=u8, varIsArray=false, location=353:15], ExprVarAccess[varName=currentRotation, index=7, scope=global, type=u8, varIsArray=false, location=353:29], ExprVarAccess[varName=x, index=1, scope=function, type=i8, varIsArray=false, location=353:46], ExprVarAccess[varName=pieceY, index=9, scope=global, type=i8, varIsArray=false, location=353:49]])
        ; addrof a.4.1{r0}, currentPiece
        lea rax, [var_5]
        ; load t.5.1{r1}, [a.4.1{r0}]
        mov cl, [rax]
        ; addrof a.6.1{r0}, currentRotation
        lea rax, [var_7]
        ; load t.7.1{r2}, [a.6.1{r0}]
        mov dl, [rax]
        ; addrof a.8.1{r0}, pieceY
        lea rax, [var_9]
        ; load t.9.1{r4}, [a.8.1{r0}]
        mov r9b, [rax]
        ; move x.3{r3}, x.3{r6}
        mov r8b, bl
        ; call t.3.1{r0} = _canPlace@u8@u8@i8@i8[t.5.1{r1}, t.7.1{r2}, x.3{r3}, t.9.1{r4}] -> bool
        call _canPlace@u8@u8@i8@i8
        ; branch t.3.1{r0} equals 0: if_59_then
        cmp al, 0
        je if_59_then
        ; move t.10.1{r0}, x.3{r6}
        mov al, bl
        ; addrof a.11.1{r1}, pieceX
        lea rcx, [var_8]
        ; store [a.11.1{r1}], t.10.1{r0}
        mov [rcx], al
        ; const {r0}, 1
        mov al, 1
        jmp _tryMove@bool_ret
if_59_then:
        ; const {r0}, 0
        mov al, 0
_tryMove@bool_ret:
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop rbx
        ret

        ; bool _rotateWithKicks@u8
        ;   rsp+64: arg nextRotation
        ;   rsp+48: var t.8.1
        ;   rsp+49: var t.6.1
        ;   rsp+50: var nextY.1
        ;   rsp+51: var yOffset.2
        ;   rsp+52: var xOffset.2
        ;   rsp+53: var x.1
        ;   rsp+54: var y.1
_rotateWithKicks@u8:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; move nextRotation{r6}, nextRotation{r1}
        mov bl, cl
        ; addrof a.7.1{r0}, pieceY
        lea rax, [var_9]
        ; load t.8.1{r0}, [a.7.1{r0}]
        mov al, [rax]
        ; addrof memVarAddr{r7}, t.8.1
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], t.8.1{r0}
        mov [r12], al
        ; addrof a.10.1{r0}, currentPiece
        lea rax, [var_5]
        ; load t.11.1{r1}, [a.10.1{r0}]
        mov cl, [rax]
        ; addrof a.12.1{r0}, currentRotation
        lea rax, [var_7]
        ; load t.13.1{r2}, [a.12.1{r0}]
        mov dl, [rax]
        ; call t.9.1{r0} = _lowestRow@u8@u8[t.11.1{r1}, t.13.1{r2}] -> i8
        call _lowestRow@u8@u8
        ; load t.8.1{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; add t.6.1{r1}, t.9.1{r0}
        add cl, al
        ; addrof memVarAddr{r7}, t.6.1
        lea r12, [rsp+49]
        ; store [memVarAddr{r7}], t.6.1{r1}
        mov [r12], cl
        ; addrof a.15.1{r0}, currentPiece
        lea rax, [var_5]
        ; load t.16.1{r1}, [a.15.1{r0}]
        mov cl, [rax]
        ; move nextRotation{r2}, nextRotation{r6}
        mov dl, bl
        ; call t.14.1{r0} = _lowestRow@u8@u8[t.16.1{r1}, nextRotation{r2}] -> i8
        call _lowestRow@u8@u8
        ; load t.6.1{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; move nextY.1{r5}, t.6.1{r1}
        mov r10b, cl
        ; sub nextY.1{r5}, t.14.1{r0}
        sub r10b, al
        ; 363:2 if _canPlace@u8@u8@i8@i8([ExprVarAccess[varName=currentPiece, index=5, scope=global, type=u8, varIsArray=false, location=363:14], ExprVarAccess[varName=nextRotation, index=0, scope=parameter, type=u8, varIsArray=false, location=363:28], ExprVarAccess[varName=pieceX, index=8, scope=global, type=i8, varIsArray=false, location=363:42], ExprVarAccess[varName=nextY, index=1, scope=function, type=i8, varIsArray=false, location=363:50]])
        ; addrof a.18.1{r0}, currentPiece
        lea rax, [var_5]
        ; load t.19.1{r1}, [a.18.1{r0}]
        mov cl, [rax]
        ; addrof a.20.1{r0}, pieceX
        lea rax, [var_8]
        ; load t.21.1{r3}, [a.20.1{r0}]
        mov r8b, [rax]
        ; move nextRotation{r2}, nextRotation{r6}
        mov dl, bl
        ; move nextY.1{r4}, nextY.1{r5}
        mov r9b, r10b
        ; addrof memVarAddr{r7}, nextY.1
        lea r12, [rsp+50]
        ; store [memVarAddr{r7}], nextY.1{r5}
        mov [r12], r10b
        ; call t.17.1{r0} = _canPlace@u8@u8@i8@i8[t.19.1{r1}, nextRotation{r2}, t.21.1{r3}, nextY.1{r4}] -> bool
        call _canPlace@u8@u8@i8@i8
        ; branch t.17.1{r0} notequals 0: if_60_then
        cmp al, 0
        jne if_60_then
        ; const yOffset.1{r0}, -1
        mov al, -1
        ; 369:2 for yOffset <= 1
        ; load nextY.1{r4}, [memVarAddr{r7}]
        mov r9b, [r12]
        ; move yOffset.2{r1}, yOffset.2{r0}
        mov cl, al
        jmp for_61
for_61_body:
        ; addrof memVarAddr{r7}, nextY.1
        lea r12, [rsp+50]
        ; store [memVarAddr{r7}], nextY.1{r4}
        mov [r12], r9b
        ; move yOffset.2{r0}, yOffset.2{r1}
        mov al, cl
        ; const xOffset.1{r1}, -1
        mov cl, -1
        ; 370:3 for xOffset <= 1
        ; addrof memVarAddr{r7}, yOffset.2
        lea r12, [rsp+51]
        ; store [memVarAddr{r7}], yOffset.2{r0}
        mov [r12], al
        ; move xOffset.2{r0}, xOffset.2{r1}
        mov al, cl
        jmp for_62
for_62_body:
        ; move xOffset.2{r1}, xOffset.2{r0}
        mov cl, al
        ; addrof memVarAddr{r7}, yOffset.2
        lea r12, [rsp+51]
        ; load yOffset.2{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; branch xOffset.2{r1} notequals 0: if_63_then
        cmp cl, 0
        jne if_63_then
        ; branch yOffset.2{r0} notequals 0: if_63_then
        cmp al, 0
        jne if_63_then
        ; addrof memVarAddr{r7}, xOffset.2
        lea r12, [rsp+52]
        ; store [memVarAddr{r7}], xOffset.2{r1}
        mov [r12], cl
        ; addrof memVarAddr{r7}, yOffset.2
        lea r12, [rsp+51]
        jmp for_62_continue
if_63_then:
        ; addrof a.26.1{r2}, pieceX
        lea rdx, [var_8]
        ; load t.27.1{r2}, [a.26.1{r2}]
        mov dl, [rdx]
        ; move x.1{r4}, t.27.1{r2}
        mov r9b, dl
        ; add x.1{r4}, xOffset.2{r1}
        add r9b, cl
        ; addrof memVarAddr{r7}, xOffset.2
        lea r12, [rsp+52]
        ; store [memVarAddr{r7}], xOffset.2{r1}
        mov [r12], cl
        ; addrof memVarAddr{r7}, nextY.1
        lea r12, [rsp+50]
        ; load nextY.1{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; move y.1{r5}, nextY.1{r1}
        mov r10b, cl
        ; add y.1{r5}, yOffset.2{r0}
        add r10b, al
        ; addrof memVarAddr{r7}, yOffset.2
        lea r12, [rsp+51]
        ; store [memVarAddr{r7}], yOffset.2{r0}
        mov [r12], al
        ; 374:5 if _canPlace@u8@u8@i8@i8([ExprVarAccess[varName=currentPiece, index=5, scope=global, type=u8, varIsArray=false, location=374:17], ExprVarAccess[varName=nextRotation, index=0, scope=parameter, type=u8, varIsArray=false, location=374:31], ExprVarAccess[varName=x, index=4, scope=function, type=i8, varIsArray=false, location=374:45], ExprVarAccess[varName=y, index=5, scope=function, type=i8, varIsArray=false, location=374:48]])
        ; addrof a.29.1{r0}, currentPiece
        lea rax, [var_5]
        ; load t.30.1{r1}, [a.29.1{r0}]
        mov cl, [rax]
        ; move nextRotation{r2}, nextRotation{r6}
        mov dl, bl
        ; move x.1{r3}, x.1{r4}
        mov r8b, r9b
        ; addrof memVarAddr{r7}, x.1
        lea r12, [rsp+53]
        ; store [memVarAddr{r7}], x.1{r4}
        mov [r12], r9b
        ; move y.1{r4}, y.1{r5}
        mov r9b, r10b
        ; addrof memVarAddr{r7}, y.1
        lea r12, [rsp+54]
        ; store [memVarAddr{r7}], y.1{r5}
        mov [r12], r10b
        ; call t.28.1{r0} = _canPlace@u8@u8@i8@i8[t.30.1{r1}, nextRotation{r2}, x.1{r3}, y.1{r4}] -> bool
        call _canPlace@u8@u8@i8@i8
        ; branch t.28.1{r0} notequals 0: if_65_then, for_62_continue
        cmp al, 0
        jne if_65_then
for_62_continue:
        ; addrof memVarAddr{r7}, xOffset.2
        lea r12, [rsp+52]
        ; load xOffset.2{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; add xOffset.5{r0}, 1
        add al, 1
for_62:
        ; branch xOffset.2{r0} lteq 1: for_62_body
        cmp al, 1
        jle for_62_body
        ; addrof memVarAddr{r7}, yOffset.2
        lea r12, [rsp+51]
        ; load yOffset.2{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; move yOffset.4{r0}, yOffset.2{r1}
        mov al, cl
        ; add yOffset.4{r0}, 1
        add al, 1
        ; move yOffset.2{r1}, yOffset.4{r0}
        mov cl, al
        ; addrof memVarAddr{r7}, nextY.1
        lea r12, [rsp+50]
        ; load nextY.1{r4}, [memVarAddr{r7}]
        mov r9b, [r12]
        jmp for_61
if_60_then:
        ; move t.22.1{r0}, nextRotation{r6}
        mov al, bl
        ; addrof a.23.1{r1}, currentRotation
        lea rcx, [var_7]
        ; store [a.23.1{r1}], t.22.1{r0}
        mov [rcx], al
        ; addrof memVarAddr{r7}, nextY.1
        lea r12, [rsp+50]
        ; load nextY.1{r4}, [memVarAddr{r7}]
        mov r9b, [r12]
        ; move t.24.1{r0}, nextY.1{r4}
        mov al, r9b
        ; addrof a.25.1{r1}, pieceY
        lea rcx, [var_9]
        ; store [a.25.1{r1}], t.24.1{r0}
        mov [rcx], al
        ; const {r0}, 1
        mov al, 1
        jmp _rotateWithKicks@u8_ret
for_61:
        ; branch yOffset.2{r1} lteq 1: for_61_body
        cmp cl, 1
        jle for_61_body
        ; const {r0}, 0
        mov al, 0
        jmp _rotateWithKicks@u8_ret
if_65_then:
        ; move t.31.1{r1}, nextRotation{r6}
        mov cl, bl
        ; addrof a.32.1{r2}, currentRotation
        lea rdx, [var_7]
        ; store [a.32.1{r2}], t.31.1{r1}
        mov [rdx], cl
        ; addrof memVarAddr{r7}, x.1
        lea r12, [rsp+53]
        ; load x.1{r3}, [memVarAddr{r7}]
        mov r8b, [r12]
        ; move t.33.1{r1}, x.1{r3}
        mov cl, r8b
        ; addrof a.34.1{r2}, pieceX
        lea rdx, [var_8]
        ; store [a.34.1{r2}], t.33.1{r1}
        mov [rdx], cl
        ; addrof memVarAddr{r7}, y.1
        lea r12, [rsp+54]
        ; load y.1{r4}, [memVarAddr{r7}]
        mov r9b, [r12]
        ; move t.35.1{r1}, y.1{r4}
        mov cl, r9b
        ; addrof a.36.1{r2}, pieceY
        lea rdx, [var_9]
        ; store [a.36.1{r2}], t.35.1{r1}
        mov [rdx], cl
        ; const {r0}, 1
        mov al, 1
_rotateWithKicks@u8_ret:
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; bool _tryRotate
_tryRotate:
        sub rsp, 8
        sub rsp, 32
        ; 388:9 return _rotateWithKicks@u8([ExprBinary[op=&, type=u8, left=ExprBinary[op=+, type=u8, left=ExprVarAccess[varName=currentRotation, index=7, scope=global, type=u8, varIsArray=false, location=388:26], right=ExprIntLiteral[value=3, type=u8, location=388:44], location=388:42], right=ExprIntLiteral[value=3, type=u8, location=388:49], location=388:47]])
        ; addrof a.3.1{r0}, currentRotation
        lea rax, [var_7]
        ; load t.4.1{r0}, [a.3.1{r0}]
        mov al, [rax]
        ; add t.2.1{r0}, 3
        add al, 3
        ; move t.1.1{r1}, t.2.1{r0}
        mov cl, al
        ; and t.1.1{r1}, 3
        and cl, 3
        ; call t.0.1{r0} = _rotateWithKicks@u8[t.1.1{r1}] -> bool
        call _rotateWithKicks@u8
        add rsp, 32
        add rsp, 8
        ret

        ; bool _tryRotateClockwise
_tryRotateClockwise:
        sub rsp, 8
        sub rsp, 32
        ; 393:9 return _rotateWithKicks@u8([ExprBinary[op=&, type=u8, left=ExprBinary[op=+, type=u8, left=ExprVarAccess[varName=currentRotation, index=7, scope=global, type=u8, varIsArray=false, location=393:26], right=ExprIntLiteral[value=1, type=u8, location=393:44], location=393:42], right=ExprIntLiteral[value=3, type=u8, location=393:49], location=393:47]])
        ; addrof a.3.1{r0}, currentRotation
        lea rax, [var_7]
        ; load t.4.1{r0}, [a.3.1{r0}]
        mov al, [rax]
        ; add t.2.1{r0}, 1
        add al, 1
        ; move t.1.1{r1}, t.2.1{r0}
        mov cl, al
        ; and t.1.1{r1}, 3
        and cl, 3
        ; call t.0.1{r0} = _rotateWithKicks@u8[t.1.1{r1}] -> bool
        call _rotateWithKicks@u8
        add rsp, 32
        add rsp, 8
        ret

        ; void _gravity
_gravity:
        sub rsp, 8
        sub rsp, 32
        ; 397:2 if _canPlace@u8@u8@i8@i8([ExprVarAccess[varName=currentPiece, index=5, scope=global, type=u8, varIsArray=false, location=397:14], ExprVarAccess[varName=currentRotation, index=7, scope=global, type=u8, varIsArray=false, location=397:28], ExprVarAccess[varName=pieceX, index=8, scope=global, type=i8, varIsArray=false, location=397:45], ExprBinary[op=+, type=i8, left=ExprVarAccess[varName=pieceY, index=9, scope=global, type=i8, varIsArray=false, location=397:53], right=ExprIntLiteral[value=1, type=i8, location=397:62], location=397:60]])
        ; addrof a.1.1{r0}, currentPiece
        lea rax, [var_5]
        ; load t.2.1{r1}, [a.1.1{r0}]
        mov cl, [rax]
        ; addrof a.3.1{r0}, currentRotation
        lea rax, [var_7]
        ; load t.4.1{r2}, [a.3.1{r0}]
        mov dl, [rax]
        ; addrof a.5.1{r0}, pieceX
        lea rax, [var_8]
        ; load t.6.1{r3}, [a.5.1{r0}]
        mov r8b, [rax]
        ; addrof a.8.1{r0}, pieceY
        lea rax, [var_9]
        ; load t.9.1{r0}, [a.8.1{r0}]
        mov al, [rax]
        ; move t.7.1{r4}, t.9.1{r0}
        mov r9b, al
        ; add t.7.1{r4}, 1
        add r9b, 1
        ; call t.0.1{r0} = _canPlace@u8@u8@i8@i8[t.2.1{r1}, t.4.1{r2}, t.6.1{r3}, t.7.1{r4}] -> bool
        call _canPlace@u8@u8@i8@i8
        ; branch t.0.1{r0} notequals 0: if_66_then
        cmp al, 0
        jne if_66_then
        ; call _lockActive[]
        call _lockActive
        jmp _gravity_ret
if_66_then:
        ; addrof a.11.1{r0}, pieceY
        lea rax, [var_9]
        ; load t.12.1{r0}, [a.11.1{r0}]
        mov al, [rax]
        ; add t.10.1{r0}, 1
        add al, 1
        ; addrof a.13.1{r1}, pieceY
        lea rcx, [var_9]
        ; store [a.13.1{r1}], t.10.1{r0}
        mov [rcx], al
_gravity_ret:
        add rsp, 32
        add rsp, 8
        ret

        ; void _hardDrop
_hardDrop:
        sub rsp, 8
        sub rsp, 32
        ; call t.0.1{r0} = _dropPositionY[] -> i8
        call _dropPositionY
        ; addrof a.1.1{r1}, pieceY
        lea rcx, [var_9]
        ; store [a.1.1{r1}], t.0.1{r0}
        mov [rcx], al
        ; call _lockActive[]
        call _lockActive
        add rsp, 32
        add rsp, 8
        ret

        ; i16 _fallDelay
_fallDelay:
        sub rsp, 8
        ; const t.1.1{r0}, 40
        mov ax, 40
        ; addrof a.2.1{r1}, level
        lea rcx, [var_12]
        ; load t.3.1{r1}, [a.2.1{r1}]
        mov cx, [rcx]
        ; div delay.1{r0}, t.3.1{r1}
        movsx rax, ax
        movsx rcx, cx
        cqo
        idiv rcx
        ; move delay.1{r3}, delay.1{r0}
        mov r8w, ax
        ; 413:2 if delay < 1
        ; branch delay.1{r3} gteq 1: if_67_end
        cmp r8w, 1
        jge if_67_end
        ; const delay.3{r0}, 1
        mov ax, 1
if_67_end:
        ; 416:9 return delay
        add rsp, 8
        ret

        ; void _clearBoard
_clearBoard:
        sub rsp, 8
        ; const index.1{r0}, 0
        mov al, 0
        ; 420:2 for index < 160
        jmp for_68
for_68_body:
        ; const t.1.1{r1}, 0
        mov cl, 0
        ; cast t.3.1{r2}(i64), index.2{r0}(u8)
        movzx rdx, al
        ; addrof t.2.1{r3}, board
        lea r8, [var_3]
        ; add t.2.2{r3}, t.3.1{r2}
        add r8, rdx
        ; store [t.2.2{r3}], t.1.1{r1}
        mov [r8], cl
        ; add index.3{r0}, 1
        add al, 1
for_68:
        ; branch index.2{r0} lt 160: for_68_body
        cmp al, 160
        jb for_68_body
        add rsp, 8
        ret

        ; bool _menuLoop
_menuLoop:
        ; save clobbered non-volatile registers
        push rbx
        sub rsp, 32
        jmp while_69
or_71:
        ; branch key.1{r6} equals 113: if_70_then
        cmp bx, 113
        je if_70_then
        ; branch key.1{r6} equals 32: if_72_then
        cmp bx, 32
        je if_72_then
        ; branch key.1{r6} equals 13: if_72_then
        cmp bx, 13
        je if_72_then
        ; branch key.1{r6} equals 10: if_72_then
        cmp bx, 10
        je if_72_then
        ; 495:3 if gameOver && key == 82 || key == 114
        ; addrof a.1.1{r0}, gameOver
        lea rax, [var_14]
        ; load t.2.1{r0}, [a.1.1{r0}]
        mov al, [rax]
        ; branch t.2.1{r0} equals 0: while_69
        cmp al, 0
        je while_69
        ; branch key.1{r6} equals 82: if_75_then
        cmp bx, 82
        je if_75_then
        ; branch key.1{r6} equals 114: if_75_then, while_69
        cmp bx, 114
        je if_75_then
while_69:
        ; call key.1{r0} = _getChar[] -> i16
        call _getChar
        ; move key.1{r6}, key.1{r0}
        mov bx, ax
        ; 489:3 if key == 81 || key == 113
        ; branch key.1{r6} notequals 81: or_71, if_70_then
        cmp bx, 81
        jne or_71
if_70_then:
        ; const {r0}, 0
        mov al, 0
        jmp _menuLoop_ret
if_72_then:
        ; const {r0}, 1
        mov al, 1
        jmp _menuLoop_ret
if_75_then:
        ; const {r0}, 1
        mov al, 1
_menuLoop_ret:
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop rbx
        ret

        ; bool _gameLoop
        ;   rsp+48: var redrawNeeded.1
        ;   rsp+50: var key.1
        ;   rsp+52: var redrawNeeded.2
        ;   rsp+54: var key.3
        ;   rsp+56: var acted.1
        ;   rsp+57: var acted.2
_gameLoop:
        sub rsp, 24
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; const arg.0.0{r1}, 2
        mov cx, 2
        ; const arg.0.1{r2}, 14
        mov dx, 14
        ; call _setCursor@i16@i16[arg.0.0{r1}, arg.0.1{r2}]
        call _setCursor@i16@i16
        ; const t.4.1{r1}, [string-1]
        lea rcx, [string_1]
        ; call _printString@@u8[t.4.1{r1}]
        call _printString@@u8
        ; const arg.2.0{r1}, 21
        mov cx, 21
        ; call _clearScreenRow@i16[arg.2.0{r1}]
        call _clearScreenRow@i16
        ; const arg.3.0{r1}, 22
        mov cx, 22
        ; call _clearScreenRow@i16[arg.3.0{r1}]
        call _clearScreenRow@i16
        ; call _clearBoard[]
        call _clearBoard
        ; const t.5.1{r0}, 0
        mov ax, 0
        ; addrof a.6.1{r1}, score
        lea rcx, [var_10]
        ; store [a.6.1{r1}], t.5.1{r0}
        mov [rcx], ax
        ; const t.7.1{r0}, 1
        mov ax, 1
        ; addrof a.8.1{r1}, level
        lea rcx, [var_12]
        ; store [a.8.1{r1}], t.7.1{r0}
        mov [rcx], ax
        ; const t.9.1{r0}, 0
        mov ax, 0
        ; addrof a.10.1{r1}, linesCleared
        lea rcx, [var_13]
        ; store [a.10.1{r1}], t.9.1{r0}
        mov [rcx], ax
        ; const t.11.1{r0}, 0
        mov al, 0
        ; addrof a.12.1{r1}, gameOver
        lea rcx, [var_14]
        ; store [a.12.1{r1}], t.11.1{r0}
        mov [rcx], al
        ; addrof a.14.1{r1}, paused
        lea rcx, [var_15]
        ; store [a.14.1{r1}], t.13.1{r0}
        mov [rcx], al
        ; const t.15.1{r0}, 1
        mov al, 1
        ; addrof a.16.1{r1}, boardDirty
        lea rcx, [var_21]
        ; store [a.16.1{r1}], t.15.1{r0}
        mov [rcx], al
        ; addrof a.18.1{r1}, scoreDirty
        lea rcx, [var_22]
        ; store [a.18.1{r1}], t.17.1{r0}
        mov [rcx], al
        ; addrof a.20.1{r1}, statusDirty
        lea rcx, [var_23]
        ; store [a.20.1{r1}], t.19.1{r0}
        mov [rcx], al
        ; call t.21.1{r0} = _randomPiece[] -> u8
        call _randomPiece
        ; addrof a.22.1{r1}, nextPiece
        lea rcx, [var_6]
        ; store [a.22.1{r1}], t.21.1{r0}
        mov [rcx], al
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
        ; move fallCounter.2{r6}, fallCounter.1{r0}
        mov bx, ax
        jmp while_78
while_78_body:
        ; const redrawNeeded.1{r0}, 0
        mov al, 0
        ; addrof memVarAddr{r7}, redrawNeeded.1
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], redrawNeeded.1{r0}
        mov [r12], al
        ; call key.1{r0} = _getCharNonBlocking[] -> i16
        call _getCharNonBlocking
        ; 532:3 if key == 0 && !paused
        ; branch key.1{r0} notequals 0: _gameLoop.no_critical_edge_52, and_80
        cmp ax, 0
        jne _gameLoop.no_critical_edge_52
        ; addrof memVarAddr{r7}, key.1
        lea r12, [rsp+50]
        ; store [memVarAddr{r7}], key.1{r0}
        mov [r12], ax
        jmp and_80
_gameLoop.no_critical_edge_52:
        ; addrof memVarAddr{r7}, key.1
        lea r12, [rsp+50]
        ; store [memVarAddr{r7}], key.1{r0}
        mov [r12], ax
        ; addrof memVarAddr{r7}, redrawNeeded.1
        lea r12, [rsp+48]
        ; load redrawNeeded.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; addrof memVarAddr{r7}, redrawNeeded.2
        lea r12, [rsp+52]
        ; store [memVarAddr{r7}], redrawNeeded.2{r0}
        mov [r12], al
        jmp if_79_end
and_80:
        ; addrof memVarAddr{r7}, key.1
        lea r12, [rsp+50]
        ; store [memVarAddr{r7}], key.1{r0}
        mov [r12], ax
        ; addrof memVarAddr{r7}, redrawNeeded.1
        lea r12, [rsp+48]
        ; load redrawNeeded.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; addrof a.25.1{r1}, paused
        lea rcx, [var_15]
        ; load t.26.1{r1}, [a.25.1{r1}]
        mov cl, [rcx]
        ; branch t.26.1{r1} equals 0: if_79_then
        cmp cl, 0
        je if_79_then
        ; addrof memVarAddr{r7}, redrawNeeded.2
        lea r12, [rsp+52]
        ; store [memVarAddr{r7}], redrawNeeded.2{r0}
        mov [r12], al
        jmp if_79_end
if_79_then:
        ; addrof memVarAddr{r7}, redrawNeeded.1
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], redrawNeeded.1{r0}
        mov [r12], al
        ; add fallCounter.4{r6}, 1
        add bx, 1
        ; 534:4 if fallCounter >= _fallDelay([])
        ; call t.27.1{r0} = _fallDelay[] -> i16
        call _fallDelay
        ; branch fallCounter.4{r6} gteq t.27.1{r0}: if_81_then
        cmp bx, ax
        jge if_81_then
        ; load redrawNeeded.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; addrof memVarAddr{r7}, redrawNeeded.2
        lea r12, [rsp+52]
        ; store [memVarAddr{r7}], redrawNeeded.2{r0}
        mov [r12], al
        jmp if_79_end
if_81_then:
        ; addrof memVarAddr{r7}, redrawNeeded.1
        lea r12, [rsp+48]
        ; load redrawNeeded.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; const fallCounter.5{r6}, 0
        mov bx, 0
        ; 536:5 if !gameOver
        ; addrof a.28.1{r1}, gameOver
        lea rcx, [var_14]
        ; load t.29.1{r1}, [a.28.1{r1}]
        mov cl, [rcx]
        ; branch t.29.1{r1} equals 0: if_82_then
        cmp cl, 0
        je if_82_then
        ; addrof memVarAddr{r7}, redrawNeeded.2
        lea r12, [rsp+52]
        ; store [memVarAddr{r7}], redrawNeeded.2{r0}
        mov [r12], al
        jmp if_79_end
if_82_then:
        ; call _gravity[]
        call _gravity
        ; const redrawNeeded.3{r0}, 1
        mov al, 1
        ; addrof memVarAddr{r7}, redrawNeeded.2
        lea r12, [rsp+52]
        ; store [memVarAddr{r7}], redrawNeeded.2{r0}
        mov [r12], al
if_79_end:
        ; addrof memVarAddr{r7}, key.1
        lea r12, [rsp+50]
        ; load key.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; branch key.1{r0} equals 81: if_83_then
        cmp ax, 81
        je if_83_then
        ; branch key.1{r0} equals 113: if_83_then
        cmp ax, 113
        je if_83_then
        ; branch key.1{r0} lt 97: if_85_end
        cmp ax, 97
        jl if_85_end
        ; branch key.1{r0} gt 122: if_85_end
        cmp ax, 122
        jg if_85_end
        ; sub key.4{r0}, 32
        sub ax, 32
if_85_end:
        ; branch key.3{r0} notequals 80: if_87_end
        cmp ax, 80
        jne if_87_end
        ; addrof a.31.1{r1}, paused
        lea rcx, [var_15]
        ; load t.32.1{r1}, [a.31.1{r1}]
        mov cl, [rcx]
        ; notlog t.30.1{r1}, t.32.1{r1}
        or cl, cl
        sete cl
        ; addrof a.33.1{r2}, paused
        lea rdx, [var_15]
        ; store [a.33.1{r2}], t.30.1{r1}
        mov [rdx], cl
        ; const fallCounter.8{r1}, 0
        mov cx, 0
        ; const t.34.1{r2}, 1
        mov dl, 1
        ; addrof a.35.1{r3}, statusDirty
        lea r8, [var_23]
        ; store [a.35.1{r3}], t.34.1{r2}
        mov [r8], dl
        ; move fallCounter.7{r6}, fallCounter.8{r1}
        mov bx, cx
if_87_end:
        ; const acted.1{r1}, 0
        mov cl, 0
        ; 555:3 if key != 0 && !gameOver && !paused
        ; branch key.3{r0} notequals 0: and_90
        cmp ax, 0
        jne and_90
        ; move acted.2{r0}, acted.1{r1}
        mov al, cl
        jmp if_88_end
and_90:
        ; addrof a.36.1{r2}, gameOver
        lea rdx, [var_14]
        ; load t.37.1{r2}, [a.36.1{r2}]
        mov dl, [rdx]
        ; branch t.37.1{r2} equals 0: and_89
        cmp dl, 0
        je and_89
        ; move acted.2{r0}, acted.1{r1}
        mov al, cl
        jmp if_88_end
and_89:
        ; addrof a.38.1{r2}, paused
        lea rdx, [var_15]
        ; load t.39.1{r2}, [a.38.1{r2}]
        mov dl, [rdx]
        ; branch t.39.1{r2} equals 0: if_88_then
        cmp dl, 0
        je if_88_then
        ; move acted.2{r0}, acted.1{r1}
        mov al, cl
        ; addrof memVarAddr{r7}, acted.2
        lea r12, [rsp+57]
        ; store [memVarAddr{r7}], acted.2{r0}
        mov [r12], al
        jmp if_88_end
if_88_then:
        ; addrof memVarAddr{r7}, acted.1
        lea r12, [rsp+56]
        ; store [memVarAddr{r7}], acted.1{r1}
        mov [r12], cl
        ; branch key.3{r0} equals -8117: if_91_then
        cmp ax, -8117
        je if_91_then
        ; branch key.3{r0} equals 65: if_91_then
        cmp ax, 65
        je if_91_then
        ; branch key.3{r0} equals -8115: if_94_then
        cmp ax, -8115
        je if_94_then
        ; branch key.3{r0} notequals 68: if_94_else, if_94_then
        cmp ax, 68
        jne if_94_else
        ; addrof memVarAddr{r7}, key.3
        lea r12, [rsp+54]
        ; store [memVarAddr{r7}], key.3{r0}
        mov [r12], ax
        jmp if_94_then
if_91_then:
        ; 557:5 if _tryMove@bool([ExprBoolLiteral[value=true, location=557:16]])
        ; const t.41.1{r1}, 1
        mov cl, 1
        ; call t.40.1{r0} = _tryMove@bool[t.41.1{r1}] -> bool
        call _tryMove@bool
        ; branch t.40.1{r0} equals 0: _gameLoop.no_critical_edge_66, if_93_then
        cmp al, 0
        je _gameLoop.no_critical_edge_66
        jmp if_93_then
if_94_else:
        ; addrof memVarAddr{r7}, key.3
        lea r12, [rsp+54]
        ; store [memVarAddr{r7}], key.3{r0}
        mov [r12], ax
        ; branch key.3{r0} equals -8120: if_97_then, or_98
        cmp ax, -8120
        je if_97_then
        jmp or_98
_gameLoop.no_critical_edge_66:
        ; addrof memVarAddr{r7}, acted.1
        lea r12, [rsp+56]
        ; load acted.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        jmp if_88_end
if_93_then:
        ; const acted.4{r0}, 1
        mov al, 1
        ; addrof memVarAddr{r7}, acted.2
        lea r12, [rsp+57]
        ; store [memVarAddr{r7}], acted.2{r0}
        mov [r12], al
        jmp if_88_end
or_98:
        ; branch key.3{r0} notequals 87: if_97_else, if_97_then
        cmp ax, 87
        jne if_97_else
        ; addrof memVarAddr{r7}, key.3
        lea r12, [rsp+54]
        ; store [memVarAddr{r7}], key.3{r0}
        mov [r12], ax
        jmp if_97_then
if_94_then:
        ; 562:5 if _tryMove@bool([ExprBoolLiteral[value=false, location=562:16]])
        ; const t.43.1{r1}, 0
        mov cl, 0
        ; call t.42.1{r0} = _tryMove@bool[t.43.1{r1}] -> bool
        call _tryMove@bool
        ; branch t.42.1{r0} equals 0: _gameLoop.no_critical_edge_69, if_96_then
        cmp al, 0
        je _gameLoop.no_critical_edge_69
        jmp if_96_then
if_97_else:
        ; addrof memVarAddr{r7}, key.3
        lea r12, [rsp+54]
        ; store [memVarAddr{r7}], key.3{r0}
        mov [r12], ax
        ; branch key.3{r0} notequals 69: if_100_else, if_100_then
        cmp ax, 69
        jne if_100_else
        jmp if_100_then
_gameLoop.no_critical_edge_69:
        ; addrof memVarAddr{r7}, acted.1
        lea r12, [rsp+56]
        ; load acted.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        jmp if_88_end
if_96_then:
        ; const acted.6{r0}, 1
        mov al, 1
        ; addrof memVarAddr{r7}, acted.2
        lea r12, [rsp+57]
        ; store [memVarAddr{r7}], acted.2{r0}
        mov [r12], al
        jmp if_88_end
if_100_else:
        ; branch key.3{r0} equals -8112: if_102_then, or_103
        cmp ax, -8112
        je if_102_then
        ; addrof memVarAddr{r7}, key.3
        lea r12, [rsp+54]
        ; store [memVarAddr{r7}], key.3{r0}
        mov [r12], ax
        jmp or_103
if_100_then:
        ; 572:5 if _tryRotateClockwise([])
        ; call t.45.1{r0} = _tryRotateClockwise[] -> bool
        call _tryRotateClockwise
        ; branch t.45.1{r0} equals 0: _gameLoop.no_critical_edge_80, if_101_then
        cmp al, 0
        je _gameLoop.no_critical_edge_80
        jmp if_101_then
if_97_then:
        ; 567:5 if _tryRotate([])
        ; call t.44.1{r0} = _tryRotate[] -> bool
        call _tryRotate
        ; branch t.44.1{r0} equals 0: _gameLoop.no_critical_edge_72, if_99_then
        cmp al, 0
        je _gameLoop.no_critical_edge_72
        jmp if_99_then
or_103:
        ; addrof memVarAddr{r7}, key.3
        lea r12, [rsp+54]
        ; store [memVarAddr{r7}], key.3{r0}
        mov [r12], ax
        ; branch key.3{r0} notequals 83: if_102_else, if_102_then
        cmp ax, 83
        jne if_102_else
        jmp if_102_then
_gameLoop.no_critical_edge_80:
        ; addrof memVarAddr{r7}, acted.1
        lea r12, [rsp+56]
        ; load acted.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        jmp if_88_end
if_101_then:
        ; const acted.9{r0}, 1
        mov al, 1
        jmp if_88_end
_gameLoop.no_critical_edge_72:
        ; addrof memVarAddr{r7}, acted.1
        lea r12, [rsp+56]
        ; load acted.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        jmp if_88_end
if_99_then:
        ; const acted.8{r0}, 1
        mov al, 1
        ; addrof memVarAddr{r7}, acted.2
        lea r12, [rsp+57]
        ; store [memVarAddr{r7}], acted.2{r0}
        mov [r12], al
        jmp if_88_end
if_102_else:
        ; branch key.3{r0} equals 32: if_104_then
        cmp ax, 32
        je if_104_then
        ; branch key.3{r0} equals 13: if_104_then, or_105
        cmp ax, 13
        je if_104_then
        ; addrof memVarAddr{r7}, key.3
        lea r12, [rsp+54]
        ; store [memVarAddr{r7}], key.3{r0}
        mov [r12], ax
        jmp or_105
if_102_then:
        ; call _gravity[]
        call _gravity
        ; const acted.10{r0}, 1
        mov al, 1
        jmp if_88_end
or_105:
        ; addrof memVarAddr{r7}, key.3
        lea r12, [rsp+54]
        ; store [memVarAddr{r7}], key.3{r0}
        mov [r12], ax
        ; branch key.3{r0} equals 10: if_104_then
        cmp ax, 10
        je if_104_then
        ; addrof memVarAddr{r7}, acted.1
        lea r12, [rsp+56]
        ; load acted.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; addrof memVarAddr{r7}, acted.2
        lea r12, [rsp+57]
        ; store [memVarAddr{r7}], acted.2{r0}
        mov [r12], al
        jmp if_88_end
if_104_then:
        ; call _hardDrop[]
        call _hardDrop
        ; const acted.11{r0}, 1
        mov al, 1
if_88_end:
        ; branch acted.2{r0} notequals 0: if_107_then
        cmp al, 0
        jne if_107_then
        ; addrof memVarAddr{r7}, redrawNeeded.2
        lea r12, [rsp+52]
        ; load redrawNeeded.2{r0}, [memVarAddr{r7}]
        mov al, [r12]
        jmp if_107_end
if_107_then:
        ; const redrawNeeded.8{r0}, 1
        mov al, 1
        ; const fallCounter.11{r1}, 0
        mov cx, 0
        ; move fallCounter.10{r6}, fallCounter.11{r1}
        mov bx, cx
if_107_end:
        ; branch redrawNeeded.7{r0} equals 0: if_108_end
        cmp al, 0
        je if_108_end
        ; call _redrawActive[]
        call _redrawActive
if_108_end:
        ; 593:3 if scoreDirty
        ; addrof a.46.1{r0}, scoreDirty
        lea rax, [var_22]
        ; load t.47.1{r0}, [a.46.1{r0}]
        mov al, [rax]
        ; branch t.47.1{r0} equals 0: if_109_end
        cmp al, 0
        je if_109_end
        ; call _drawScore[]
        call _drawScore
if_109_end:
        ; 596:3 if statusDirty
        ; addrof a.48.1{r0}, statusDirty
        lea rax, [var_23]
        ; load t.49.1{r0}, [a.48.1{r0}]
        mov al, [rax]
        ; branch t.49.1{r0} equals 0: if_110_end
        cmp al, 0
        je if_110_end
        ; call _drawStatus[]
        call _drawStatus
if_110_end:
        ; 599:3 if !gameOver
        ; addrof a.50.1{r0}, gameOver
        lea rax, [var_14]
        ; load t.51.1{r0}, [a.50.1{r0}]
        mov al, [rax]
        ; branch t.51.1{r0} notequals 0: while_78
        cmp al, 0
        jne while_78
        ; call _waitFrame[]
        call _waitFrame
while_78:
        ; addrof a.23.1{r0}, gameOver
        lea rax, [var_14]
        ; load t.24.1{r0}, [a.23.1{r0}]
        mov al, [rax]
        ; branch t.24.1{r0} equals 0: while_78_body
        cmp al, 0
        je while_78_body
        ; const {r0}, 1
        mov al, 1
        jmp _gameLoop_ret
if_83_then:
        ; const {r0}, 0
        mov al, 0
_gameLoop_ret:
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 24
        ret

        ; void _drawMenu
_drawMenu:
        ; save clobbered non-volatile registers
        push rbx
        sub rsp, 32
        ; const row.1{r0}, 0
        mov al, 0
        ; 611:3 for row < 24
        ; move row.2{r6}, row.1{r0}
        mov bl, al
        jmp for_112
for_112_body:
        ; cast t.1.1{r1}(i16), row.2{r6}(u8)
        movzx cx, bl
        ; call _clearScreenRow@i16[t.1.1{r1}]
        call _clearScreenRow@i16
        ; move row.3{r0}, row.2{r6}
        mov al, bl
        ; add row.3{r0}, 1
        add al, 1
        ; move row.2{r6}, row.3{r0}
        mov bl, al
for_112:
        ; branch row.2{r6} lt 24: for_112_body
        cmp bl, 24
        jb for_112_body
        ; const arg.1.0{r1}, 0
        mov cx, 0
        ; const arg.1.1{r2}, 0
        mov dx, 0
        ; call _setCursor@i16@i16[arg.1.0{r1}, arg.1.1{r2}]
        call _setCursor@i16@i16
        ; const t.2.1{r1}, [string-4]
        lea rcx, [string_4]
        ; call _printString@@u8[t.2.1{r1}]
        call _printString@@u8
        ; const arg.3.0{r1}, 2
        mov cx, 2
        ; const arg.3.1{r2}, 14
        mov dx, 14
        ; call _setCursor@i16@i16[arg.3.0{r1}, arg.3.1{r2}]
        call _setCursor@i16@i16
        ; const t.3.1{r1}, [string-1]
        lea rcx, [string_1]
        ; call _printString@@u8[t.3.1{r1}]
        call _printString@@u8
        ; call _clearBoard[]
        call _clearBoard
        ; call _drawBoard[]
        call _drawBoard
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop rbx
        ret

        ; void _main
_main:
        sub rsp, 8
        sub rsp, 32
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
        ; const t.4.1{r0}, 0
        mov eax, 0
        ; addrof a.5.1{r1}, __random__
        lea rcx, [var_2]
        ; store [a.5.1{r1}], t.4.1{r0}
        mov [rcx], eax
        ; const t.6.1{r0}, [string-0]
        lea rax, [string_0]
        ; addrof a.7.1{r1}, shapeData
        lea rcx, [var_4]
        ; store [a.7.1{r1}], t.6.1{r0}
        mov [rcx], rax
        ; const t.8.1{r0}, 0
        mov al, 0
        ; addrof a.9.1{r1}, currentPiece
        lea rcx, [var_5]
        ; store [a.9.1{r1}], t.8.1{r0}
        mov [rcx], al
        ; addrof a.11.1{r1}, nextPiece
        lea rcx, [var_6]
        ; store [a.11.1{r1}], t.10.1{r0}
        mov [rcx], al
        ; addrof a.13.1{r1}, currentRotation
        lea rcx, [var_7]
        ; store [a.13.1{r1}], t.12.1{r0}
        mov [rcx], al
        ; const t.14.1{r0}, 0
        mov al, 0
        ; addrof a.15.1{r1}, pieceX
        lea rcx, [var_8]
        ; store [a.15.1{r1}], t.14.1{r0}
        mov [rcx], al
        ; addrof a.17.1{r1}, pieceY
        lea rcx, [var_9]
        ; store [a.17.1{r1}], t.16.1{r0}
        mov [rcx], al
        ; const t.18.1{r0}, 0
        mov ax, 0
        ; addrof a.19.1{r1}, score
        lea rcx, [var_10]
        ; store [a.19.1{r1}], t.18.1{r0}
        mov [rcx], ax
        ; addrof a.21.1{r1}, highscore
        lea rcx, [var_11]
        ; store [a.21.1{r1}], t.20.1{r0}
        mov [rcx], ax
        ; addrof a.23.1{r1}, level
        lea rcx, [var_12]
        ; store [a.23.1{r1}], t.22.1{r0}
        mov [rcx], ax
        ; addrof a.25.1{r1}, linesCleared
        lea rcx, [var_13]
        ; store [a.25.1{r1}], t.24.1{r0}
        mov [rcx], ax
        ; const t.26.1{r0}, 0
        mov al, 0
        ; addrof a.27.1{r1}, gameOver
        lea rcx, [var_14]
        ; store [a.27.1{r1}], t.26.1{r0}
        mov [rcx], al
        ; addrof a.29.1{r1}, paused
        lea rcx, [var_15]
        ; store [a.29.1{r1}], t.28.1{r0}
        mov [rcx], al
        ; const t.30.1{r0}, 0
        mov al, 0
        ; addrof a.31.1{r1}, drawnX
        lea rcx, [var_16]
        ; store [a.31.1{r1}], t.30.1{r0}
        mov [rcx], al
        ; addrof a.33.1{r1}, drawnY
        lea rcx, [var_17]
        ; store [a.33.1{r1}], t.32.1{r0}
        mov [rcx], al
        ; const t.34.1{r0}, 0
        mov al, 0
        ; addrof a.35.1{r1}, drawnRotation
        lea rcx, [var_18]
        ; store [a.35.1{r1}], t.34.1{r0}
        mov [rcx], al
        ; addrof a.37.1{r1}, drawnPiece
        lea rcx, [var_19]
        ; store [a.37.1{r1}], t.36.1{r0}
        mov [rcx], al
        ; const t.38.1{r0}, 0
        mov al, 0
        ; addrof a.39.1{r1}, drawnValid
        lea rcx, [var_20]
        ; store [a.39.1{r1}], t.38.1{r0}
        mov [rcx], al
        ; addrof a.41.1{r1}, boardDirty
        lea rcx, [var_21]
        ; store [a.41.1{r1}], t.40.1{r0}
        mov [rcx], al
        ; addrof a.43.1{r1}, scoreDirty
        lea rcx, [var_22]
        ; store [a.43.1{r1}], t.42.1{r0}
        mov [rcx], al
        ; addrof a.45.1{r1}, statusDirty
        lea rcx, [var_23]
        ; store [a.45.1{r1}], t.44.1{r0}
        mov [rcx], al
        ; end initialize global variables
        ; const t.46.1{r0}, 0
        mov ax, 0
        ; const arg.0.0{r1}, 7439742
        mov ecx, 7439742
        ; call _initRandom@i32[arg.0.0{r1}]
        call _initRandom@i32
        ; call _drawMenu[]
        call _drawMenu
        ; 630:2 while true
        jmp while_113
if_114_end:
        ; 638:3 if !_gameLoop([])
        ; call t.51.1{r0} = _gameLoop[] -> bool
        call _gameLoop
        ; branch t.51.1{r0} equals 0: while_113_break, while_113
        cmp al, 0
        je while_113_break
while_113:
        ; const arg.3.0{r1}, 21
        mov cx, 21
        ; const arg.3.1{r2}, 0
        mov dx, 0
        ; call _setCursor@i16@i16[arg.3.0{r1}, arg.3.1{r2}]
        call _setCursor@i16@i16
        ; const t.48.1{r1}, [string-10]
        lea rcx, [string_10]
        ; call _printString@@u8[t.48.1{r1}]
        call _printString@@u8
        ; const arg.5.0{r1}, 22
        mov cx, 22
        ; const arg.5.1{r2}, 0
        mov dx, 0
        ; call _setCursor@i16@i16[arg.5.0{r1}, arg.5.1{r2}]
        call _setCursor@i16@i16
        ; const t.49.1{r1}, [string-11]
        lea rcx, [string_11]
        ; call _printString@@u8[t.49.1{r1}]
        call _printString@@u8
        ; 635:3 if !_menuLoop([])
        ; call t.50.1{r0} = _menuLoop[] -> bool
        call _menuLoop
        ; branch t.50.1{r0} notequals 0: if_114_end, while_113_break
        cmp al, 0
        jne if_114_end
while_113_break:
        ; const arg.8.0{r1}, 23
        mov cx, 23
        ; const arg.8.1{r2}, 0
        mov dx, 0
        ; call _setCursor@i16@i16[arg.8.0{r1}, arg.8.1{r2}]
        call _setCursor@i16@i16
        add rsp, 32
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

        ; i16 _getChar
_getChar:
        push   rbx
        sub    rsp, 20h
          call [_getch]
          test al, al
          js   .1
          jnz  .2
          dec  al
.1:
          mov  rbx, rax
          shl  rbx, 8
          call [_getch]
          or   rax, rbx
.2:
        add    rsp, 20h
        pop    rbx
        ret

        ; i16 _____getCharNonBlocking
_____getCharNonBlocking:
        sub    rsp, 28h
          call  [_kbhit]
          test  eax, eax
          jz    .no_key
          call  [_getch]
          movzx eax, al
          add   rsp, 28h
          ret
.no_key:
          mov   rax, -1
          add   rsp, 28h
          ret

        ; void _setCursor@i16@i16
_setCursor@i16@i16:
        sub     rsp, 28h
        shl     rcx, 16
        movsxd  rcx, ecx
        movsx   rdx, dx
        add     rdx, rcx
        lea     rcx, [hStdOut]
        mov     rcx, [rcx]
        call   [SetConsoleCursorPosition]
        add     rsp, 28h
        ret

        ; void _waitFrame
_waitFrame:
        sub  rsp, 28h
        mov  ecx, 25
        call [Sleep]
        add  rsp, 28h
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
        ; variable 2: __random__ (i32/4)
        var_2 rb 4
        ; variable 3: board[] (u8*/160)
        var_3 rb 160
        ; variable 4: shapeData (u8*/8)
        var_4 rb 8
        ; variable 5: currentPiece (u8/1)
        var_5 rb 1
        ; variable 6: nextPiece (u8/1)
        var_6 rb 1
        ; variable 7: currentRotation (u8/1)
        var_7 rb 1
        ; variable 8: pieceX (i8/1)
        var_8 rb 1
        ; variable 9: pieceY (i8/1)
        var_9 rb 1
        ; variable 10: score (i16/2)
        var_10 rb 2
        ; variable 11: highscore (i16/2)
        var_11 rb 2
        ; variable 12: level (i16/2)
        var_12 rb 2
        ; variable 13: linesCleared (i16/2)
        var_13 rb 2
        ; variable 14: gameOver (bool/1)
        var_14 rb 1
        ; variable 15: paused (bool/1)
        var_15 rb 1
        ; variable 16: drawnX (i8/1)
        var_16 rb 1
        ; variable 17: drawnY (i8/1)
        var_17 rb 1
        ; variable 18: drawnRotation (u8/1)
        var_18 rb 1
        ; variable 19: drawnPiece (u8/1)
        var_19 rb 1
        ; variable 20: drawnValid (bool/1)
        var_20 rb 1
        ; variable 21: boardDirty (bool/1)
        var_21 rb 1
        ; variable 22: scoreDirty (bool/1)
        var_22 rb 1
        ; variable 23: statusDirty (bool/1)
        var_23 rb 1

section '.data' data readable
        string_0 db 0x05, 0x06, 0x07, 0x08, 0x06, 0x07, 0x0a, 0x0b, 0x01, 0x02, 0x03, 0x06, 0x02, 0x03, 0x05, 0x06, 0x01, 0x02, 0x06, 0x07, 0x01, 0x05, 0x06, 0x07, 0x03, 0x05, 0x06, 0x07, 0x00
        string_1 db '+----------+', 0x00
        string_2 db 'Next', 0x00
        string_3 db '    ', 0x00
        string_4 db 'Tetris', 0x00
        string_5 db 'Score: ', 0x00
        string_6 db 'Highscore: ', 0x00
        string_7 db 'Game over!', 0x00
        string_8 db 'Paused', 0x00
        string_9 db 'Level ', 0x00
        string_10 db 'Space/Enter: start', 0x00
        string_11 db 'Q: quit', 0x00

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
