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
        ; 37:3 if c == 27
        ; branch c.2{r8} equals 27: if_3_then
        cmp bx, 27
        je if_3_then
        ; branch c.2{r8} notequals 91: while_1
        cmp bx, 91
        jne while_1
        ; call c.3{r0} = _____getChar[] -> i16
        call _____getChar
        ; 45:3 if c == 65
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
        ; 32:3 if c != 27
        ; branch c.1{r0} equals 27: if_2_end
        cmp ax, 27
        je if_2_end
        ; 33:11 return c
        jmp _getChar_ret
if_3_then:
        ; 38:11 return c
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
        ; const t.2.1{r1}, [string-0]
        lea rdi, [string_0]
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

        ; void _printUint@u8
        ;   rsp+0: arg number
_printUint@u8:
        sub rsp, 8
        ; cast t.1.1{r1}(i64), number{r1}(u8)
        movzx rdi, dil
        ; call _printUint@i64[t.1.1{r1}]
        call _printUint@i64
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
        jmp while_9
_printUint@i64.no_critical_edge_4:
        ; move pos.2{r0}, pos.3{r2}
        mov al, sil
while_9:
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
        jmp for_11
for_11_body:
        ; add length.3{r0}, 1
        add rax, 1
        ; add str.2{r1}, 1
        add rdi, 1
for_11:
        ; load t.2.1{r2}, [str.1{r1}]
        mov sil, [rdi]
        ; branch t.2.1{r2} notequals 0: for_11_body
        cmp sil, 0
        jne for_11_body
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
        lea rdi, [var_0]
        ; store [a.2.1{r1}], t.1.1{r0}
        mov [rdi], eax
        add rsp, 8
        ret

        ; i32 _random
_random:
        sub rsp, 8
        ; addrof a.5.1{r0}, __random__
        lea rax, [var_0]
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
        lea rax, [var_0]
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

        ; bool _isDalekOrWreckageAt@i16
        ;   rsp+0: arg pos
_isDalekOrWreckageAt@i16:
        sub rsp, 8
        ; const i.1{r0}, 0
        mov al, 0
        ; 35:2 for i < dalekCount
        jmp for_12
for_12_body:
        ; 36:3 if [...] & 32767 == pos
        ; cast t.7.1{r2}(i64), i.2{r0}(u8)
        movzx rsi, al
        ; const t.8.1{r3}, 2
        mov rdx, 2
        ; mul t.8.2{r3}, t.7.1{r2}
        imul  rdx, rsi
        ; addrof t.6.1{r2}, positions
        lea rsi, [var_1]
        ; add t.6.2{r2}, t.8.2{r3}
        add rsi, rdx
        ; load t.5.1{r2}, [t.6.2{r2}]
        mov si, [rsi]
        ; and t.4.1{r2}, 32767
        and si, 32767
        ; branch t.4.1{r2} equals pos{r1}: if_13_then
        cmp si, di
        je if_13_then
        ; add i.3{r0}, 1
        add al, 1
for_12:
        ; addrof a.2.1{r2}, dalekCount
        lea rsi, [var_2]
        ; load t.3.1{r2}, [a.2.1{r2}]
        mov sil, [rsi]
        ; branch i.2{r0} lt t.3.1{r2}: for_12_body
        cmp al, sil
        jb for_12_body
        ; const {r0}, 0
        mov al, 0
        jmp _isDalekOrWreckageAt@i16_ret
if_13_then:
        ; const {r0}, 1
        mov al, 1
_isDalekOrWreckageAt@i16_ret:
        add rsp, 8
        ret

        ; u8 _posToX@i16
        ;   rsp+0: arg pos
_posToX@i16:
        sub rsp, 8
        ; 44:25 return (u8)
        ; move t.2.1{r0}, pos{r1}
        mov ax, di
        ; and t.2.1{r0}, 255
        and ax, 255
        ; cast t.1.1{r0}(u8), t.2.1{r0}(i16)
        add rsp, 8
        ret

        ; u8 _posToY@i16
        ;   rsp+0: arg pos
_posToY@i16:
        sub rsp, 8
        ; 48:43 return (u8)
        ; move t.3.1{r0}, pos{r1}
        mov ax, di
        ; shiftright t.3.1{r0}, 8
        sar ax, 8
        ; and t.2.1{r0}, 127
        and ax, 127
        ; cast t.1.1{r0}(u8), t.2.1{r0}(i16)
        add rsp, 8
        ret

        ; void _setCursor@i16
        ;   rsp+32: arg pos
_setCursor@i16:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; move pos{r8}, pos{r1}
        mov bx, di
        ; call t.3.1{r0} = _posToY@i16[pos{r1}] -> u8
        call _posToY@i16
        ; cast t.2.1{r0}(i16), t.3.1{r0}(u8)
        movzx ax, al
        ; move t.1.1{r9}, t.2.1{r0}
        mov r12w, ax
        ; add t.1.1{r9}, 2
        add r12w, 2
        ; move pos{r1}, pos{r8}
        mov di, bx
        ; call t.6.1{r0} = _posToX@i16[pos{r1}] -> u8
        call _posToX@i16
        ; cast t.5.1{r0}(i16), t.6.1{r0}(u8)
        movzx ax, al
        ; move t.4.1{r2}, t.5.1{r0}
        mov si, ax
        ; add t.4.1{r2}, 1
        add si, 1
        ; move t.1.1{r1}, t.1.1{r9}
        mov di, r12w
        ; call _setCursor@i16@i16[t.1.1{r1}, t.4.1{r2}]
        call _setCursor@i16@i16
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
        ret

        ; void _drawObject@u8@i16
        ;   rsp+24: arg chr
        ;   rsp+26: arg pos
_drawObject@u8@i16:
        sub rsp, 16
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        ; move chr{r8}, chr{r1}
        mov bl, dil
        ; move pos{r1}, pos{r2}
        mov di, si
        ; call _setCursor@i16[pos{r1}]
        call _setCursor@i16
        ; move chr{r1}, chr{r8}
        mov dil, bl
        ; call _printChar@u8[chr{r1}]
        call _printChar@u8
        ; restore clobbered non-volatile registers
        pop rbx
        pop r10
        pop r9
        add rsp, 16
        ret

        ; void _drawBoxLine@u8@u8@u8@u8
        ;   rsp+32: arg firstChar
        ;   rsp+33: arg count
        ;   rsp+34: arg interior
        ;   rsp+35: arg lastChar
_drawBoxLine@u8@u8@u8@u8:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; move count{r8}, count{r2}
        mov bl, sil
        ; addrof memVarAddr{r9}, interior
        lea r12, [rsp+34]
        ; store [memVarAddr{r9}], interior{r3}
        mov [r12], dl
        ; addrof memVarAddr{r9}, lastChar
        lea r12, [rsp+35]
        ; store [memVarAddr{r9}], lastChar{r4}
        mov [r12], cl
        ; call _printChar@u8[firstChar{r1}]
        call _printChar@u8
        ; move i.1{r0}, count{r8}
        mov al, bl
        ; 63:2 for i > 0
        jmp for_14
for_14_body:
        ; addrof memVarAddr{r9}, interior
        lea r12, [rsp+34]
        ; load interior{r3}, [memVarAddr{r9}]
        mov dl, [r12]
        ; move interior{r1}, interior{r3}
        mov dil, dl
        ; call _printChar@u8[interior{r1}]
        call _printChar@u8
        ; move i.3{r0}, i.2{r8}
        mov al, bl
        ; sub i.3{r0}, 1
        sub al, 1
        ; move i.2{r8}, i.3{r0}
        mov bl, al
for_14:
        ; branch i.2{r8} gt 0: for_14_body
        cmp bl, 0
        ja for_14_body
        ; addrof memVarAddr{r9}, lastChar
        lea r12, [rsp+35]
        ; load lastChar{r4}, [memVarAddr{r9}]
        mov cl, [r12]
        ; move lastChar{r1}, lastChar{r4}
        mov dil, cl
        ; call _printChar@u8[lastChar{r1}]
        call _printChar@u8
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
        ret

        ; void _drawBox@u8@u8@u8@u8
        ;   rsp+32: arg left
        ;   rsp+33: arg top
        ;   rsp+34: arg width
        ;   rsp+35: arg height
        ;   rsp+36: var top.2
        ;   rsp+37: var h.2
_drawBox@u8@u8@u8@u8:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; move left{r8}, left{r1}
        mov bl, dil
        ; addrof memVarAddr{r9}, width
        lea r12, [rsp+34]
        ; store [memVarAddr{r9}], width{r3}
        mov [r12], dl
        ; addrof memVarAddr{r9}, height
        lea r12, [rsp+35]
        ; store [memVarAddr{r9}], height{r4}
        mov [r12], cl
        ; cast t.5.1{r1}(i16), top{r2}(u8)
        movzx di, sil
        ; addrof memVarAddr{r9}, top
        lea r12, [rsp+33]
        ; store [memVarAddr{r9}], top{r2}
        mov [r12], sil
        ; cast t.6.1{r2}(i16), left{r8}(u8)
        movzx si, bl
        ; call _setCursor@i16@i16[t.5.1{r1}, t.6.1{r2}]
        call _setCursor@i16@i16
        ; addrof memVarAddr{r9}, width
        lea r12, [rsp+34]
        ; load width{r3}, [memVarAddr{r9}]
        mov dl, [r12]
        ; move width{r2}, width{r3}
        mov sil, dl
        ; const arg.1.0{r1}, 43
        mov dil, 43
        ; const arg.1.2{r3}, 45
        mov dl, 45
        ; const arg.1.3{r4}, 43
        mov cl, 43
        ; call _drawBoxLine@u8@u8@u8@u8[arg.1.0{r1}, width{r2}, arg.1.2{r3}, arg.1.3{r4}]
        call _drawBoxLine@u8@u8@u8@u8
        ; addrof memVarAddr{r9}, top
        lea r12, [rsp+33]
        ; load top{r2}, [memVarAddr{r9}]
        mov sil, [r12]
        ; move top.1{r0}, top{r2}
        mov al, sil
        ; add top.1{r0}, 1
        add al, 1
        ; addrof memVarAddr{r9}, height
        lea r12, [rsp+35]
        ; load height{r4}, [memVarAddr{r9}]
        mov cl, [r12]
        ; move h.1{r1}, height{r4}
        mov dil, cl
        ; 73:2 for h > 0
        ; addrof memVarAddr{r9}, h.2
        lea r12, [rsp+37]
        ; store [memVarAddr{r9}], h.2{r1}
        mov [r12], dil
        jmp for_15
for_15_body:
        ; addrof memVarAddr{r9}, h.2
        lea r12, [rsp+37]
        ; store [memVarAddr{r9}], h.2{r1}
        mov [r12], dil
        ; cast t.7.1{r1}(i16), top.2{r0}(u8)
        movzx di, al
        ; addrof memVarAddr{r9}, top.2
        lea r12, [rsp+36]
        ; store [memVarAddr{r9}], top.2{r0}
        mov [r12], al
        ; cast t.8.1{r2}(i16), left{r8}(u8)
        movzx si, bl
        ; call _setCursor@i16@i16[t.7.1{r1}, t.8.1{r2}]
        call _setCursor@i16@i16
        ; addrof memVarAddr{r9}, width
        lea r12, [rsp+34]
        ; load width{r3}, [memVarAddr{r9}]
        mov dl, [r12]
        ; move width{r2}, width{r3}
        mov sil, dl
        ; const arg.3.0{r1}, 124
        mov dil, 124
        ; const arg.3.2{r3}, 32
        mov dl, 32
        ; const arg.3.3{r4}, 124
        mov cl, 124
        ; call _drawBoxLine@u8@u8@u8@u8[arg.3.0{r1}, width{r2}, arg.3.2{r3}, arg.3.3{r4}]
        call _drawBoxLine@u8@u8@u8@u8
        ; addrof memVarAddr{r9}, top.2
        lea r12, [rsp+36]
        ; load top.2{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; add top.3{r0}, 1
        add al, 1
        ; addrof memVarAddr{r9}, h.2
        lea r12, [rsp+37]
        ; load h.2{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; sub h.3{r1}, 1
        sub dil, 1
for_15:
        ; branch h.2{r1} gt 0: for_15_body
        cmp dil, 0
        ja for_15_body
        ; cast t.9.1{r1}(i16), top.2{r0}(u8)
        movzx di, al
        ; cast t.10.1{r2}(i16), left{r8}(u8)
        movzx si, bl
        ; call _setCursor@i16@i16[t.9.1{r1}, t.10.1{r2}]
        call _setCursor@i16@i16
        ; addrof memVarAddr{r9}, width
        lea r12, [rsp+34]
        ; load width{r3}, [memVarAddr{r9}]
        mov dl, [r12]
        ; move width{r2}, width{r3}
        mov sil, dl
        ; const arg.5.0{r1}, 43
        mov dil, 43
        ; const arg.5.2{r3}, 45
        mov dl, 45
        ; const arg.5.3{r4}, 43
        mov cl, 43
        ; call _drawBoxLine@u8@u8@u8@u8[arg.5.0{r1}, width{r2}, arg.5.2{r3}, arg.5.3{r4}]
        call _drawBoxLine@u8@u8@u8@u8
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
        ret

        ; void _drawOutline
_drawOutline:
        sub rsp, 8
        ; const arg.0.0{r1}, 0
        mov dil, 0
        ; const arg.0.1{r2}, 1
        mov sil, 1
        ; const arg.0.2{r3}, 32
        mov dl, 32
        ; const arg.0.3{r4}, 16
        mov cl, 16
        ; call _drawBox@u8@u8@u8@u8[arg.0.0{r1}, arg.0.1{r2}, arg.0.2{r3}, arg.0.3{r4}]
        call _drawBox@u8@u8@u8@u8
        add rsp, 8
        ret

        ; i16 _randomPos
_randomPos:
        sub rsp, 8
        ; call t.1.1{r0} = _random16[] -> i16
        call _random16
        ; and rnd.1{r0}, 511
        and ax, 511
        ; 88:34 return rnd >> 5 << 8 | rnd & 31
        ; move t.4.1{r1}, rnd.1{r0}
        mov di, ax
        ; shiftright t.4.1{r1}, 5
        sar di, 5
        ; shiftleft t.3.1{r1}, 8
        sal di, 8
        ; and t.5.1{r0}, 31
        and ax, 31
        ; or t.2.1{r1}, t.5.1{r0}
        or di, ax
        ; move t.2.1{r0}, t.2.1{r1}
        mov ax, di
        add rsp, 8
        ret

        ; u8 _distance@u8@u8
        ;   rsp+0: arg a
        ;   rsp+1: arg b
_distance@u8@u8:
        sub rsp, 8
        ; branch a{r1} gt b{r2}: if_16_then
        cmp dil, sil
        ja if_16_then
        ; 95:11 return a - b
        ; move t.3.1{r0}, a{r1}
        mov al, dil
        ; sub t.3.1{r0}, b{r2}
        sub al, sil
        jmp _distance@u8@u8_ret
if_16_then:
        ; 93:12 return b - a
        ; sub t.2.1{r2}, a{r1}
        sub sil, dil
        ; move t.2.1{r0}, t.2.1{r2}
        mov al, sil
_distance@u8@u8_ret:
        add rsp, 8
        ret

        ; i16 _spawnDalek
        ;   rsp+32: var playerY.1
        ;   rsp+34: var pos.1
        ;   rsp+36: var x.1
        ;   rsp+37: var y.1
_spawnDalek:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; addrof a.5.1{r0}, playerPos
        lea rax, [var_4]
        ; load t.6.1{r1}, [a.5.1{r0}]
        mov di, [rax]
        ; call playerX.1{r0} = _posToX@i16[t.6.1{r1}] -> u8
        call _posToX@i16
        ; move playerX.1{r8}, playerX.1{r0}
        mov bl, al
        ; addrof a.7.1{r0}, playerPos
        lea rax, [var_4]
        ; load t.8.1{r1}, [a.7.1{r0}]
        mov di, [rax]
        ; call playerY.1{r0} = _posToY@i16[t.8.1{r1}] -> u8
        call _posToY@i16
        ; addrof memVarAddr{r9}, playerY.1
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], playerY.1{r0}
        mov [r12], al
        ; 101:2 while true
        jmp while_17
if_18_end:
        ; addrof memVarAddr{r9}, pos.1
        lea r12, [rsp+34]
        ; load pos.1{r0}, [memVarAddr{r9}]
        mov ax, [r12]
        ; move pos.1{r1}, pos.1{r0}
        mov di, ax
        ; call x.1{r0} = _posToX@i16[pos.1{r1}] -> u8
        call _posToX@i16
        ; addrof memVarAddr{r9}, x.1
        lea r12, [rsp+36]
        ; store [memVarAddr{r9}], x.1{r0}
        mov [r12], al
        ; addrof memVarAddr{r9}, pos.1
        lea r12, [rsp+34]
        ; load pos.1{r0}, [memVarAddr{r9}]
        mov ax, [r12]
        ; move pos.1{r1}, pos.1{r0}
        mov di, ax
        ; call y.1{r0} = _posToY@i16[pos.1{r1}] -> u8
        call _posToY@i16
        ; addrof memVarAddr{r9}, y.1
        lea r12, [rsp+37]
        ; store [memVarAddr{r9}], y.1{r0}
        mov [r12], al
        ; 109:3 if _distance@u8@u8([ExprVarAccess[varName=playerX, index=0, scope=function, type=u8, varIsArray=false, location=109:15], ExprVarAccess[varName=x, index=3, scope=function, type=u8, varIsArray=false, location=109:24]]) < 2 && _distance@u8@u8([ExprVarAccess[varName=playerY, index=1, scope=function, type=u8, varIsArray=false, location=110:15], ExprVarAccess[varName=y, index=4, scope=function, type=u8, varIsArray=false, location=110:24]]) < 2
        ; move playerX.1{r1}, playerX.1{r8}
        mov dil, bl
        ; addrof memVarAddr{r9}, x.1
        lea r12, [rsp+36]
        ; load x.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; move x.1{r2}, x.1{r0}
        mov sil, al
        ; call t.10.1{r0} = _distance@u8@u8[playerX.1{r1}, x.1{r2}] -> u8
        call _distance@u8@u8
        ; branch t.10.1{r0} gteq 2: if_19_end
        cmp al, 2
        jae if_19_end
        ; addrof memVarAddr{r9}, playerY.1
        lea r12, [rsp+32]
        ; load playerY.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; move playerY.1{r1}, playerY.1{r0}
        mov dil, al
        ; addrof memVarAddr{r9}, y.1
        lea r12, [rsp+37]
        ; load y.1{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; move y.1{r2}, y.1{r0}
        mov sil, al
        ; call t.11.1{r0} = _distance@u8@u8[playerY.1{r1}, y.1{r2}] -> u8
        call _distance@u8@u8
        ; branch t.11.1{r0} gteq 2: if_19_end, while_17
        cmp al, 2
        jae if_19_end
while_17:
        ; call pos.1{r0} = _randomPos[] -> i16
        call _randomPos
        ; 103:3 if _isDalekOrWreckageAt@i16([ExprVarAccess[varName=pos, index=2, scope=function, type=i16, varIsArray=false, location=103:26]])
        ; move pos.1{r1}, pos.1{r0}
        mov di, ax
        ; addrof memVarAddr{r9}, pos.1
        lea r12, [rsp+34]
        ; store [memVarAddr{r9}], pos.1{r0}
        mov [r12], ax
        ; call t.9.1{r0} = _isDalekOrWreckageAt@i16[pos.1{r1}] -> bool
        call _isDalekOrWreckageAt@i16
        ; branch t.9.1{r0} notequals 0: while_17, if_18_end
        cmp al, 0
        jne while_17
        jmp if_18_end
if_19_end:
        ; addrof a.14.1{r0}, dalekCount
        lea rax, [var_2]
        ; load t.15.1{r0}, [a.14.1{r0}]
        mov al, [rax]
        ; cast t.13.1{r0}(i64), t.15.1{r0}(u8)
        movzx rax, al
        ; const t.16.1{r1}, 2
        mov rdi, 2
        ; mul t.16.2{r1}, t.13.1{r0}
        imul  rdi, rax
        ; addrof t.12.1{r0}, positions
        lea rax, [var_1]
        ; add t.12.2{r0}, t.16.2{r1}
        add rax, rdi
        ; addrof memVarAddr{r9}, pos.1
        lea r12, [rsp+34]
        ; load pos.1{r1}, [memVarAddr{r9}]
        mov di, [r12]
        ; store [t.12.2{r0}], pos.1{r1}
        mov [rax], di
        ; addrof a.18.1{r0}, dalekCount
        lea rax, [var_2]
        ; load t.19.1{r0}, [a.18.1{r0}]
        mov al, [rax]
        ; add t.17.1{r0}, 1
        add al, 1
        ; addrof a.20.1{r2}, dalekCount
        lea rsi, [var_2]
        ; store [a.20.1{r2}], t.17.1{r0}
        mov [rsi], al
        ; addrof a.22.1{r0}, daleksAlive
        lea rax, [var_3]
        ; load t.23.1{r0}, [a.22.1{r0}]
        mov al, [rax]
        ; add t.21.1{r0}, 1
        add al, 1
        ; addrof a.24.1{r2}, daleksAlive
        lea rsi, [var_3]
        ; store [a.24.1{r2}], t.21.1{r0}
        mov [rsi], al
        ; 116:10 return pos
        ; move pos.1{r0}, pos.1{r1}
        mov ax, di
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
        ret

        ; bool _movePlayer
        ;   rsp+32: var pos.1
        ;   rsp+34: var x.1
_movePlayer:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; addrof a.4.1{r0}, playerPos
        lea rax, [var_4]
        ; load t.5.1{r2}, [a.4.1{r0}]
        mov si, [rax]
        ; const arg.0.0{r1}, 64
        mov dil, 64
        ; call _drawObject@u8@i16[arg.0.0{r1}, t.5.1{r2}]
        call _drawObject@u8@i16
        ; addrof a.6.1{r0}, playerPos
        lea rax, [var_4]
        ; load t.7.1{r1}, [a.6.1{r0}]
        mov di, [rax]
        ; call _setCursor@i16[t.7.1{r1}]
        call _setCursor@i16
        ; 125:2 while true
        jmp while_21
if_22_end:
        ; branch key.1{r8} lt 97: if_23_end
        cmp bx, 97
        jl if_23_end
        ; branch key.1{r8} gt 122: if_23_end
        cmp bx, 122
        jg if_23_end
        ; move key.3{r0}, key.1{r8}
        mov ax, bx
        ; sub key.3{r0}, 32
        sub ax, 32
        ; move key.2{r8}, key.3{r0}
        mov bx, ax
if_23_end:
        ; branch key.2{r8} equals 83: if_25_then
        cmp bx, 83
        je if_25_then
        ; addrof a.8.1{r0}, playerPos
        lea rax, [var_4]
        ; load pos.1{r0}, [a.8.1{r0}]
        mov ax, [rax]
        ; move pos.1{r1}, pos.1{r0}
        mov di, ax
        ; addrof memVarAddr{r9}, pos.1
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], pos.1{r0}
        mov [r12], ax
        ; call x.1{r0} = _posToX@i16[pos.1{r1}] -> u8
        call _posToX@i16
        ; addrof memVarAddr{r9}, x.1
        lea r12, [rsp+34]
        ; store [memVarAddr{r9}], x.1{r0}
        mov [r12], al
        ; addrof memVarAddr{r9}, pos.1
        lea r12, [rsp+32]
        ; load pos.1{r0}, [memVarAddr{r9}]
        mov ax, [r12]
        ; move pos.1{r1}, pos.1{r0}
        mov di, ax
        ; call y.1{r0} = _posToY@i16[pos.1{r1}] -> u8
        call _posToY@i16
        ; 142:3 if x > 0 && key == 81 || key == 65 || key == 90
        ; addrof memVarAddr{r9}, x.1
        lea r12, [rsp+34]
        ; load x.1{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; branch x.1{r1} gt 0: and_27
        cmp dil, 0
        ja and_27
        ; addrof memVarAddr{r9}, pos.1
        lea r12, [rsp+32]
        ; load pos.1{r2}, [memVarAddr{r9}]
        mov si, [r12]
        jmp if_26_end
and_27:
        ; addrof memVarAddr{r9}, pos.1
        lea r12, [rsp+32]
        ; load pos.1{r2}, [memVarAddr{r9}]
        mov si, [r12]
        ; branch key.2{r8} equals 81: if_26_then
        cmp bx, 81
        je if_26_then
        ; branch key.2{r8} equals 65: if_26_then
        cmp bx, 65
        je if_26_then
        ; branch key.2{r8} notequals 90: if_26_end, if_26_then
        cmp bx, 90
        jne if_26_end
if_26_then:
        ; sub pos.5{r2}, 1
        sub si, 1
if_26_end:
        ; branch x.1{r1} lt 31: and_31
        cmp dil, 31
        jb and_31
        ; move pos.4{r1}, pos.2{r2}
        mov di, si
        jmp if_30_end
and_31:
        ; branch key.2{r8} equals 69: if_30_then
        cmp bx, 69
        je if_30_then
        ; branch key.2{r8} equals 68: if_30_then
        cmp bx, 68
        je if_30_then
        ; branch key.2{r8} equals 67: if_30_then
        cmp bx, 67
        je if_30_then
        ; move pos.4{r1}, pos.2{r2}
        mov di, si
        jmp if_30_end
if_30_then:
        ; move pos.8{r1}, pos.2{r2}
        mov di, si
        ; add pos.8{r1}, 1
        add di, 1
if_30_end:
        ; branch y.1{r0} lteq 0: if_34_end
        cmp al, 0
        jbe if_34_end
        ; branch key.2{r8} equals 81: if_34_then
        cmp bx, 81
        je if_34_then
        ; branch key.2{r8} equals 87: if_34_then
        cmp bx, 87
        je if_34_then
        ; branch key.2{r8} notequals 69: if_34_end, if_34_then
        cmp bx, 69
        jne if_34_end
if_34_then:
        ; sub pos.11{r1}, 256
        sub di, 256
if_34_end:
        ; branch y.1{r0} lt 15: and_39
        cmp al, 15
        jb and_39
        ; move pos.10{r0}, pos.7{r1}
        mov ax, di
        jmp if_38_end
and_39:
        ; branch key.2{r8} equals 90: if_38_then
        cmp bx, 90
        je if_38_then
        ; branch key.2{r8} equals 88: if_38_then
        cmp bx, 88
        je if_38_then
        ; branch key.2{r8} equals 67: if_38_then
        cmp bx, 67
        je if_38_then
        ; move pos.10{r0}, pos.7{r1}
        mov ax, di
        jmp if_38_end
if_38_then:
        ; move pos.14{r0}, pos.7{r1}
        mov ax, di
        ; add pos.14{r0}, 256
        add ax, 256
if_38_end:
        ; branch key.2{r8} equals 84: while_43
        cmp bx, 84
        je while_43
        ; move pos.13{r8}, pos.10{r0}
        mov bx, ax
        jmp if_42_end
if_44_end:
        ; 161:5 if _isDalekOrWreckageAt@i16([ExprVarAccess[varName=pos, index=1, scope=function, type=i16, varIsArray=false, location=161:28]])
        ; move pos.15{r1}, pos.15{r8}
        mov di, bx
        ; call t.11.1{r0} = _isDalekOrWreckageAt@i16[pos.15{r1}] -> bool
        call _isDalekOrWreckageAt@i16
        ; branch t.11.1{r0} equals 0: if_42_end, while_43
        cmp al, 0
        je if_42_end
while_43:
        ; call pos.15{r0} = _randomPos[] -> i16
        call _randomPos
        ; move pos.15{r8}, pos.15{r0}
        mov bx, ax
        ; 157:5 if pos == playerPos
        ; addrof a.9.1{r0}, playerPos
        lea rax, [var_4]
        ; load t.10.1{r0}, [a.9.1{r0}]
        mov ax, [rax]
        ; branch pos.15{r8} equals t.10.1{r0}: while_43, if_44_end
        cmp bx, ax
        je while_43
        jmp if_44_end
if_42_end:
        ; 169:3 if pos == playerPos
        ; addrof a.12.1{r0}, playerPos
        lea rax, [var_4]
        ; load t.13.1{r0}, [a.12.1{r0}]
        mov ax, [rax]
        ; branch pos.13{r8} equals t.13.1{r0}: while_21
        cmp bx, ax
        je while_21
        ; 173:3 if _isDalekOrWreckageAt@i16([ExprVarAccess[varName=pos, index=1, scope=function, type=i16, varIsArray=false, location=173:26]])
        ; move pos.13{r1}, pos.13{r8}
        mov di, bx
        ; call t.14.1{r0} = _isDalekOrWreckageAt@i16[pos.13{r1}] -> bool
        call _isDalekOrWreckageAt@i16
        ; branch t.14.1{r0} equals 0: if_47_end, while_21
        cmp al, 0
        je if_47_end
while_21:
        ; call key.1{r0} = _getChar[] -> i16
        call _getChar
        ; move key.1{r8}, key.1{r0}
        mov bx, ax
        ; 127:3 if key == 27
        ; branch key.1{r8} notequals 27: if_22_end
        cmp bx, 27
        jne if_22_end
        ; const {r0}, 0
        mov al, 0
        jmp _movePlayer_ret
if_25_then:
        ; const {r0}, 1
        mov al, 1
        jmp _movePlayer_ret
if_47_end:
        ; addrof a.15.1{r1}, playerPos
        lea rdi, [var_4]
        ; load t.16.1{r2}, [a.15.1{r1}]
        mov si, [rdi]
        ; const arg.8.0{r1}, 32
        mov dil, 32
        ; call _drawObject@u8@i16[arg.8.0{r1}, t.16.1{r2}]
        call _drawObject@u8@i16
        ; move t.17.1{r0}, pos.13{r8}
        mov ax, bx
        ; addrof a.18.1{r1}, playerPos
        lea rdi, [var_4]
        ; store [a.18.1{r1}], t.17.1{r0}
        mov [rdi], ax
        ; move pos.13{r2}, pos.13{r8}
        mov si, bx
        ; const arg.9.0{r1}, 64
        mov dil, 64
        ; call _drawObject@u8@i16[arg.9.0{r1}, pos.13{r2}]
        call _drawObject@u8@i16
        ; const {r0}, 1
        mov al, 1
_movePlayer_ret:
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
        ret

        ; void _detectCollisions
        ;   rsp+32: var j.2
        ;   rsp+34: var pos1.3
        ;   rsp+36: var pos1.4
_detectCollisions:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; const i.1{r0}, 0
        mov al, 0
        ; 187:2 for i < dalekCount
        ; move i.2{r8}, i.1{r0}
        mov bl, al
        jmp for_48
for_48_body:
        ; cast t.9.1{r0}(i64), i.2{r8}(u8)
        movzx rax, bl
        ; const t.10.1{r1}, 2
        mov rdi, 2
        ; mul t.10.2{r1}, t.9.1{r0}
        imul  rdi, rax
        ; addrof t.8.1{r0}, positions
        lea rax, [var_1]
        ; add t.8.2{r0}, t.10.2{r1}
        add rax, rdi
        ; load pos1.1{r0}, [t.8.2{r0}]
        mov ax, [rax]
        ; move j.1{r1}, i.2{r8}
        mov dil, bl
        ; add j.1{r1}, 1
        add dil, 1
        ; 189:3 for j < dalekCount
        jmp for_49
for_49_body:
        ; cast t.14.1{r2}(i64), j.2{r1}(u8)
        movzx rsi, dil
        ; const t.15.1{r3}, 2
        mov rdx, 2
        ; mul t.15.2{r3}, t.14.1{r2}
        imul  rdx, rsi
        ; addrof t.13.1{r2}, positions
        lea rsi, [var_1]
        ; add t.13.2{r2}, t.15.2{r3}
        add rsi, rdx
        ; load pos2.1{r2}, [t.13.2{r2}]
        mov si, [rsi]
        ; move t.16.1{r3}, pos1.2{r0}
        mov dx, ax
        ; xor t.16.1{r3}, pos2.1{r2}
        xor dx, si
        ; and result.1{r3}, 32767
        and dx, 32767
        ; 192:4 if result != 0
        ; branch result.1{r3} equals 0: if_50_end
        cmp dx, 0
        je if_50_end
        ; addrof memVarAddr{r9}, j.2
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], j.2{r1}
        mov [r12], dil
        jmp for_49_continue
if_50_end:
        ; 196:4 if pos1 & -32768 == 0
        ; move t.17.1{r3}, pos1.2{r0}
        mov dx, ax
        ; and t.17.1{r3}, -32768
        and dx, -32768
        ; branch t.17.1{r3} notequals 0: if_51_end
        cmp dx, 0
        jne if_51_end
        ; or pos1.5{r0}, -32768
        or ax, -32768
        ; cast t.19.1{r3}(i64), i.2{r8}(u8)
        movzx rdx, bl
        ; const t.20.1{r4}, 2
        mov rcx, 2
        ; mul t.20.2{r4}, t.19.1{r3}
        imul  rcx, rdx
        ; addrof t.18.1{r3}, positions
        lea rdx, [var_1]
        ; add t.18.2{r3}, t.20.2{r4}
        add rdx, rcx
        ; store [t.18.2{r3}], pos1.5{r0}
        mov [rdx], ax
        ; addrof a.22.1{r3}, daleksAlive
        lea rdx, [var_3]
        ; load t.23.1{r3}, [a.22.1{r3}]
        mov dl, [rdx]
        ; sub t.21.1{r3}, 1
        sub dl, 1
        ; addrof a.24.1{r4}, daleksAlive
        lea rcx, [var_3]
        ; store [a.24.1{r4}], t.21.1{r3}
        mov [rcx], dl
if_51_end:
        ; 201:4 if pos2 & -32768 == 0
        ; move t.25.1{r3}, pos2.1{r2}
        mov dx, si
        ; and t.25.1{r3}, -32768
        and dx, -32768
        ; branch t.25.1{r3} equals 0: if_52_then
        cmp dx, 0
        je if_52_then
        ; addrof memVarAddr{r9}, j.2
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], j.2{r1}
        mov [r12], dil
        jmp if_52_end
if_52_then:
        ; or pos2.3{r2}, -32768
        or si, -32768
        ; cast t.27.1{r3}(i64), j.2{r1}(u8)
        movzx rdx, dil
        ; addrof memVarAddr{r9}, j.2
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], j.2{r1}
        mov [r12], dil
        ; const t.28.1{r1}, 2
        mov rdi, 2
        ; mul t.28.2{r1}, t.27.1{r3}
        imul  rdi, rdx
        ; addrof t.26.1{r3}, positions
        lea rdx, [var_1]
        ; add t.26.2{r3}, t.28.2{r1}
        add rdx, rdi
        ; store [t.26.2{r3}], pos2.3{r2}
        mov [rdx], si
        ; addrof a.30.1{r1}, daleksAlive
        lea rdi, [var_3]
        ; load t.31.1{r1}, [a.30.1{r1}]
        mov dil, [rdi]
        ; sub t.29.1{r1}, 1
        sub dil, 1
        ; addrof a.32.1{r2}, daleksAlive
        lea rsi, [var_3]
        ; store [a.32.1{r2}], t.29.1{r1}
        mov [rsi], dil
if_52_end:
        ; move pos.1{r2}, pos1.4{r0}
        mov si, ax
        ; and pos.1{r2}, 32767
        and si, 32767
        ; 207:4 if pos != playerPos
        ; addrof a.33.1{r1}, playerPos
        lea rdi, [var_4]
        ; load t.34.1{r1}, [a.33.1{r1}]
        mov di, [rdi]
        ; branch pos.1{r2} notequals t.34.1{r1}: if_53_then
        cmp si, di
        jne if_53_then
        ; addrof memVarAddr{r9}, pos1.3
        lea r12, [rsp+34]
        ; store [memVarAddr{r9}], pos1.3{r0}
        mov [r12], ax
        jmp for_49_continue
if_53_then:
        ; addrof memVarAddr{r9}, pos1.4
        lea r12, [rsp+36]
        ; store [memVarAddr{r9}], pos1.4{r0}
        mov [r12], ax
        ; const arg.0.0{r1}, 59
        mov dil, 59
        ; call _drawObject@u8@i16[arg.0.0{r1}, pos.1{r2}]
        call _drawObject@u8@i16
        ; load pos1.4{r0}, [memVarAddr{r9}]
        mov ax, [r12]
for_49_continue:
        ; addrof memVarAddr{r9}, j.2
        lea r12, [rsp+32]
        ; load j.2{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; add j.4{r1}, 1
        add dil, 1
for_49:
        ; addrof a.11.1{r2}, dalekCount
        lea rsi, [var_2]
        ; load t.12.1{r2}, [a.11.1{r2}]
        mov sil, [rsi]
        ; branch j.2{r1} lt t.12.1{r2}: for_49_body
        cmp dil, sil
        jb for_49_body
        ; move i.4{r0}, i.2{r8}
        mov al, bl
        ; add i.4{r0}, 1
        add al, 1
        ; move i.2{r8}, i.4{r0}
        mov bl, al
for_48:
        ; addrof a.6.1{r0}, dalekCount
        lea rax, [var_2]
        ; load t.7.1{r0}, [a.6.1{r0}]
        mov al, [rax]
        ; branch i.2{r8} lt t.7.1{r0}: for_48_body
        cmp bl, al
        jb for_48_body
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 8
        ret

        ; void _hideAllDaleks
_hideAllDaleks:
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        ; const i.1{r0}, 0
        mov al, 0
        ; 215:2 for i < dalekCount
        ; move i.2{r8}, i.1{r0}
        mov bl, al
        jmp for_54
for_54_body:
        ; cast t.5.1{r0}(i64), i.2{r8}(u8)
        movzx rax, bl
        ; const t.6.1{r1}, 2
        mov rdi, 2
        ; mul t.6.2{r1}, t.5.1{r0}
        imul  rdi, rax
        ; addrof t.4.1{r0}, positions
        lea rax, [var_1]
        ; add t.4.2{r0}, t.6.2{r1}
        add rax, rdi
        ; load pos.1{r2}, [t.4.2{r0}]
        mov si, [rax]
        ; 217:3 if pos & -32768 != 0
        ; move t.7.1{r0}, pos.1{r2}
        mov ax, si
        ; and t.7.1{r0}, -32768
        and ax, -32768
        ; branch t.7.1{r0} notequals 0: for_54_continue
        cmp ax, 0
        jne for_54_continue
        ; const arg.0.0{r1}, 32
        mov dil, 32
        ; call _drawObject@u8@i16[arg.0.0{r1}, pos.1{r2}]
        call _drawObject@u8@i16
for_54_continue:
        ; move i.4{r0}, i.2{r8}
        mov al, bl
        ; add i.4{r0}, 1
        add al, 1
        ; move i.2{r8}, i.4{r0}
        mov bl, al
for_54:
        ; addrof a.2.1{r0}, dalekCount
        lea rax, [var_2]
        ; load t.3.1{r0}, [a.2.1{r0}]
        mov al, [rax]
        ; branch i.2{r8} lt t.3.1{r0}: for_54_body
        cmp bl, al
        jb for_54_body
        ; restore clobbered non-volatile registers
        pop rbx
        pop r10
        pop r9
        ret

        ; bool _moveDaleks
        ;   rsp+32: var playerY.1
        ;   rsp+33: var alive.2
        ;   rsp+34: var i.2
        ;   rsp+36: var pos.1
        ;   rsp+38: var alive.3
        ;   rsp+39: var x.1
        ;   rsp+40: var pos.6
        ;   rsp+42: var alive.6
_moveDaleks:
        sub rsp, 24
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; call _hideAllDaleks[]
        call _hideAllDaleks
        ; addrof a.7.1{r0}, playerPos
        lea rax, [var_4]
        ; load t.8.1{r1}, [a.7.1{r0}]
        mov di, [rax]
        ; call playerX.1{r0} = _posToX@i16[t.8.1{r1}] -> u8
        call _posToX@i16
        ; move playerX.1{r8}, playerX.1{r0}
        mov bl, al
        ; addrof a.9.1{r0}, playerPos
        lea rax, [var_4]
        ; load t.10.1{r1}, [a.9.1{r0}]
        mov di, [rax]
        ; call playerY.1{r0} = _posToY@i16[t.10.1{r1}] -> u8
        call _posToY@i16
        ; addrof memVarAddr{r9}, playerY.1
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], playerY.1{r0}
        mov [r12], al
        ; const alive.1{r0}, 1
        mov al, 1
        ; const i.1{r1}, 0
        mov dil, 0
        ; 232:2 for i < dalekCount
        ; addrof memVarAddr{r9}, alive.2
        lea r12, [rsp+33]
        ; store [memVarAddr{r9}], alive.2{r0}
        mov [r12], al
        jmp for_56
for_56_body:
        ; addrof memVarAddr{r9}, alive.2
        lea r12, [rsp+33]
        ; load alive.2{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; cast t.14.1{r2}(i64), i.2{r1}(u8)
        movzx rsi, dil
        ; addrof memVarAddr{r9}, i.2
        lea r12, [rsp+34]
        ; store [memVarAddr{r9}], i.2{r1}
        mov [r12], dil
        ; const t.15.1{r1}, 2
        mov rdi, 2
        ; mul t.15.2{r1}, t.14.1{r2}
        imul  rdi, rsi
        ; addrof t.13.1{r2}, positions
        lea rsi, [var_1]
        ; add t.13.2{r2}, t.15.2{r1}
        add rsi, rdi
        ; load pos.1{r2}, [t.13.2{r2}]
        mov si, [rsi]
        ; 234:3 if pos & -32768 != 0
        ; move t.16.1{r1}, pos.1{r2}
        mov di, si
        ; and t.16.1{r1}, -32768
        and di, -32768
        ; branch t.16.1{r1} equals 0: if_57_end
        cmp di, 0
        je if_57_end
        ; addrof memVarAddr{r9}, alive.3
        lea r12, [rsp+38]
        ; store [memVarAddr{r9}], alive.3{r0}
        mov [r12], al
        jmp for_56_continue
if_57_end:
        ; addrof memVarAddr{r9}, alive.2
        lea r12, [rsp+33]
        ; store [memVarAddr{r9}], alive.2{r0}
        mov [r12], al
        ; move pos.1{r1}, pos.1{r2}
        mov di, si
        ; addrof memVarAddr{r9}, pos.1
        lea r12, [rsp+36]
        ; store [memVarAddr{r9}], pos.1{r2}
        mov [r12], si
        ; call x.1{r0} = _posToX@i16[pos.1{r1}] -> u8
        call _posToX@i16
        ; addrof memVarAddr{r9}, x.1
        lea r12, [rsp+39]
        ; store [memVarAddr{r9}], x.1{r0}
        mov [r12], al
        ; addrof memVarAddr{r9}, pos.1
        lea r12, [rsp+36]
        ; load pos.1{r0}, [memVarAddr{r9}]
        mov ax, [r12]
        ; move pos.1{r1}, pos.1{r0}
        mov di, ax
        ; call y.1{r0} = _posToY@i16[pos.1{r1}] -> u8
        call _posToY@i16
        ; 240:3 if x < playerX
        ; addrof memVarAddr{r9}, x.1
        lea r12, [rsp+39]
        ; load x.1{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; branch x.1{r1} lt playerX.1{r8}: if_58_then
        cmp dil, bl
        jb if_58_then
        ; branch x.1{r1} lteq playerX.1{r8}: _moveDaleks.no_critical_edge_22, if_59_then
        cmp dil, bl
        jbe _moveDaleks.no_critical_edge_22
        jmp if_59_then
if_58_then:
        ; addrof memVarAddr{r9}, pos.1
        lea r12, [rsp+36]
        ; load pos.1{r1}, [memVarAddr{r9}]
        mov di, [r12]
        ; add pos.2{r1}, 1
        add di, 1
        jmp if_58_end
_moveDaleks.no_critical_edge_22:
        ; addrof memVarAddr{r9}, pos.1
        lea r12, [rsp+36]
        ; load pos.1{r1}, [memVarAddr{r9}]
        mov di, [r12]
        jmp if_58_end
if_59_then:
        ; addrof memVarAddr{r9}, pos.1
        lea r12, [rsp+36]
        ; load pos.1{r1}, [memVarAddr{r9}]
        mov di, [r12]
        ; sub pos.4{r1}, 1
        sub di, 1
if_58_end:
        ; addrof memVarAddr{r9}, playerY.1
        lea r12, [rsp+32]
        ; load playerY.1{r2}, [memVarAddr{r9}]
        mov sil, [r12]
        ; branch y.1{r0} lt playerY.1{r2}: if_60_then
        cmp al, sil
        jb if_60_then
        ; branch y.1{r0} lteq playerY.1{r2}: _moveDaleks.no_critical_edge_23, if_61_then
        cmp al, sil
        jbe _moveDaleks.no_critical_edge_23
        jmp if_61_then
if_60_then:
        ; addrof memVarAddr{r9}, playerY.1
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], playerY.1{r2}
        mov [r12], sil
        ; move pos.5{r0}, pos.3{r1}
        mov ax, di
        ; add pos.5{r0}, 256
        add ax, 256
        jmp if_60_end
_moveDaleks.no_critical_edge_23:
        ; addrof memVarAddr{r9}, playerY.1
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], playerY.1{r2}
        mov [r12], sil
        ; move pos.6{r0}, pos.3{r1}
        mov ax, di
        jmp if_60_end
if_61_then:
        ; addrof memVarAddr{r9}, playerY.1
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], playerY.1{r2}
        mov [r12], sil
        ; move pos.7{r0}, pos.3{r1}
        mov ax, di
        ; sub pos.7{r0}, 256
        sub ax, 256
if_60_end:
        ; addrof memVarAddr{r9}, i.2
        lea r12, [rsp+34]
        ; load i.2{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; cast t.18.1{r2}(i64), i.2{r1}(u8)
        movzx rsi, dil
        ; const t.19.1{r1}, 2
        mov rdi, 2
        ; mul t.19.2{r1}, t.18.1{r2}
        imul  rdi, rsi
        ; addrof t.17.1{r2}, positions
        lea rsi, [var_1]
        ; add t.17.2{r2}, t.19.2{r1}
        add rsi, rdi
        ; store [t.17.2{r2}], pos.6{r0}
        mov [rsi], ax
        ; 255:3 if pos == playerPos
        ; addrof a.20.1{r1}, playerPos
        lea rdi, [var_4]
        ; load t.21.1{r1}, [a.20.1{r1}]
        mov di, [rdi]
        ; branch pos.6{r0} equals t.21.1{r1}: if_62_then
        cmp ax, di
        je if_62_then
        ; move pos.6{r2}, pos.6{r0}
        mov si, ax
        ; const arg.5.0{r1}, 65
        mov dil, 65
        ; call _drawObject@u8@i16[arg.5.0{r1}, pos.6{r2}]
        call _drawObject@u8@i16
        ; addrof memVarAddr{r9}, alive.2
        lea r12, [rsp+33]
        ; load alive.2{r0}, [memVarAddr{r9}]
        mov al, [r12]
        jmp for_56_continue
if_62_then:
        ; addrof memVarAddr{r9}, pos.6
        lea r12, [rsp+40]
        ; store [memVarAddr{r9}], pos.6{r0}
        mov [r12], ax
        ; addrof memVarAddr{r9}, alive.2
        lea r12, [rsp+33]
        ; load alive.2{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; branch alive.2{r0} notequals 0: if_63_then
        cmp al, 0
        jne if_63_then
        ; addrof memVarAddr{r9}, alive.3
        lea r12, [rsp+38]
        ; store [memVarAddr{r9}], alive.3{r0}
        mov [r12], al
        jmp for_56_continue
if_63_then:
        ; const alive.6{r0}, 0
        mov al, 0
        ; addrof memVarAddr{r9}, alive.6
        lea r12, [rsp+42]
        ; store [memVarAddr{r9}], alive.6{r0}
        mov [r12], al
        ; addrof memVarAddr{r9}, pos.6
        lea r12, [rsp+40]
        ; load pos.6{r2}, [memVarAddr{r9}]
        mov si, [r12]
        ; const arg.6.0{r1}, 43
        mov dil, 43
        ; call _drawObject@u8@i16[arg.6.0{r1}, pos.6{r2}]
        call _drawObject@u8@i16
        ; addrof memVarAddr{r9}, alive.6
        lea r12, [rsp+42]
        ; load alive.6{r0}, [memVarAddr{r9}]
        mov al, [r12]
for_56_continue:
        ; addrof memVarAddr{r9}, i.2
        lea r12, [rsp+34]
        ; load i.2{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; add i.4{r1}, 1
        add dil, 1
        ; addrof memVarAddr{r9}, alive.2
        lea r12, [rsp+33]
        ; store [memVarAddr{r9}], alive.2{r0}
        mov [r12], al
for_56:
        ; addrof a.11.1{r0}, dalekCount
        lea rax, [var_2]
        ; load t.12.1{r0}, [a.11.1{r0}]
        mov al, [rax]
        ; branch i.2{r1} lt t.12.1{r0}: for_56_body
        cmp dil, al
        jb for_56_body
        ; call _detectCollisions[]
        call _detectCollisions
        ; 267:15 return alive && daleksAlive > 0
        ; 267:15 logic and
        ; addrof memVarAddr{r9}, alive.2
        lea r12, [rsp+33]
        ; load alive.2{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; branch t.22.1{r0} equals 0: _moveDaleks_ret
        cmp al, 0
        je _moveDaleks_ret
        ; addrof a.23.1{r0}, daleksAlive
        lea rax, [var_3]
        ; load t.24.1{r0}, [a.23.1{r0}]
        mov al, [rax]
        ; gt t.22.3{r0}, t.24.1{r0}, 0
        cmp al, 0
        seta al
_moveDaleks_ret:
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        pop r10
        pop r9
        add rsp, 24
        ret

        ; void _printDaleksLeft
_printDaleksLeft:
        sub rsp, 8
        ; const arg.0.0{r1}, 0
        mov di, 0
        ; const arg.0.1{r2}, 20
        mov si, 20
        ; call _setCursor@i16@i16[arg.0.0{r1}, arg.0.1{r2}]
        call _setCursor@i16@i16
        ; addrof a.0.1{r0}, daleksAlive
        lea rax, [var_3]
        ; load t.1.1{r1}, [a.0.1{r0}]
        mov dil, [rax]
        ; call _printUint@u8[t.1.1{r1}]
        call _printUint@u8
        ; const arg.2.0{r1}, 32
        mov dil, 32
        ; call _printChar@u8[arg.2.0{r1}]
        call _printChar@u8
        add rsp, 8
        ret

        ; void _main
        ;   rsp+32: var i.2
        ;   rsp+33: var top.1
        ;   rsp+34: var left.1
        ;   rsp+35: var top.2
        ;   rsp+36: var left.2
        ;   rsp+37: var left.4
        ;   rsp+38: var left.5
_main:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push r9
        push r10
        push rbx
        push r12
        ; begin initialize global variables
        ; const t.9.1{r0}, 0
        mov eax, 0
        ; addrof a.10.1{r1}, __random__
        lea rdi, [var_0]
        ; store [a.10.1{r1}], t.9.1{r0}
        mov [rdi], eax
        ; const t.11.1{r0}, 0
        mov al, 0
        ; addrof a.12.1{r1}, dalekCount
        lea rdi, [var_2]
        ; store [a.12.1{r1}], t.11.1{r0}
        mov [rdi], al
        ; addrof a.14.1{r1}, daleksAlive
        lea rdi, [var_3]
        ; store [a.14.1{r1}], t.13.1{r0}
        mov [rdi], al
        ; const t.15.1{r0}, 0
        mov ax, 0
        ; addrof a.16.1{r1}, playerPos
        lea rdi, [var_4]
        ; store [a.16.1{r1}], t.15.1{r0}
        mov [rdi], ax
        ; end initialize global variables
        ; const arg.0.0{r1}, 7439742
        mov edi, 7439742
        ; call _initRandom@i32[arg.0.0{r1}]
        call _initRandom@i32
        ; const arg.1.0{r1}, 12
        mov dil, 12
        ; call _printChar@u8[arg.1.0{r1}]
        call _printChar@u8
        ; const t.17.1{r1}, [string-1]
        lea rdi, [string_1]
        ; call _printString@@u8[t.17.1{r1}]
        call _printString@@u8
        ; const initialDalekCount.1{r0}, 8
        mov al, 8
        ; 283:2 while true
        ; move initialDalekCount.2{r8}, initialDalekCount.1{r0}
        mov bl, al
        jmp while_65
for_66_body:
        ; addrof memVarAddr{r9}, i.2
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], i.2{r0}
        mov [r12], al
        ; call pos.1{r0} = _spawnDalek[] -> i16
        call _spawnDalek
        ; move pos.1{r2}, pos.1{r0}
        mov si, ax
        ; const arg.4.0{r1}, 65
        mov dil, 65
        ; call _drawObject@u8@i16[arg.4.0{r1}, pos.1{r2}]
        call _drawObject@u8@i16
        ; load i.2{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; sub i.3{r0}, 1
        sub al, 1
for_66:
        ; branch i.2{r0} lteq 0: while_67, for_66_body
        cmp al, 0
        jbe while_67
        ; addrof memVarAddr{r9}, i.2
        lea r12, [rsp+32]
        ; store [memVarAddr{r9}], i.2{r0}
        mov [r12], al
        jmp for_66_body
if_68_end:
        ; 302:4 if !_moveDaleks([])
        ; call t.25.1{r0} = _moveDaleks[] -> bool
        call _moveDaleks
        ; branch t.25.1{r0} equals 0: while_67_break, while_67
        cmp al, 0
        je while_67_break
while_67:
        ; call _printDaleksLeft[]
        call _printDaleksLeft
        ; 298:4 if !_movePlayer([])
        ; call t.24.1{r0} = _movePlayer[] -> bool
        call _movePlayer
        ; branch t.24.1{r0} notequals 0: if_68_end, while_67_break
        cmp al, 0
        jne if_68_end
while_67_break:
        ; call _printDaleksLeft[]
        call _printDaleksLeft
        ; 309:3 if daleksAlive > 0
        ; addrof a.26.1{r0}, daleksAlive
        lea rax, [var_3]
        ; load t.27.1{r0}, [a.26.1{r0}]
        mov al, [rax]
        ; branch t.27.1{r0} gt 0: if_70_then
        cmp al, 0
        ja if_70_then
        ; const top.1{r0}, 7
        mov al, 7
        ; const left.1{r2}, 7
        mov sil, 7
        ; move left.1{r1}, left.1{r2}
        mov dil, sil
        ; addrof memVarAddr{r9}, left.1
        lea r12, [rsp+34]
        ; store [memVarAddr{r9}], left.1{r2}
        mov [r12], sil
        ; addrof memVarAddr{r9}, top.1
        lea r12, [rsp+33]
        ; store [memVarAddr{r9}], top.1{r0}
        mov [r12], al
        ; const arg.9.2{r3}, 19
        mov dl, 19
        ; const arg.9.3{r4}, 4
        mov cl, 4
        ; call _drawBox@u8@u8@u8@u8[left.1{r1}, top.1{r2}, arg.9.2{r3}, arg.9.3{r4}]
        call _drawBox@u8@u8@u8@u8
        ; load top.1{r2}, [memVarAddr{r9}]
        mov sil, [r12]
        ; move top.2{r0}, top.1{r2}
        mov al, sil
        ; add top.2{r0}, 2
        add al, 2
        ; move left.2{r1}, left.2{r0}
        mov dil, al
        ; cast t.34.1{r2}(i16), top.2{r0}(u8)
        movzx si, al
        ; addrof memVarAddr{r9}, top.2
        lea r12, [rsp+35]
        ; store [memVarAddr{r9}], top.2{r0}
        mov [r12], al
        ; move t.35.1{r0}, t.35.1{r2}
        mov ax, si
        ; addrof memVarAddr{r9}, left.2
        lea r12, [rsp+36]
        ; store [memVarAddr{r9}], left.2{r1}
        mov [r12], dil
        ; move t.34.1{r1}, t.34.1{r2}
        mov di, si
        ; call _setCursor@i16@i16[t.34.1{r1}, t.35.1{r2}]
        call _setCursor@i16@i16
        ; const t.36.1{r1}, [string-4]
        lea rdi, [string_4]
        ; call _printString@@u8[t.36.1{r1}]
        call _printString@@u8
        ; addrof memVarAddr{r9}, top.2
        lea r12, [rsp+35]
        ; load top.2{r0}, [memVarAddr{r9}]
        mov al, [r12]
        ; add top.3{r0}, 1
        add al, 1
        ; addrof memVarAddr{r9}, left.2
        lea r12, [rsp+36]
        ; load left.2{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; add left.3{r1}, 6
        add dil, 6
        ; cast t.37.1{r0}(i16), top.3{r0}(u8)
        movzx ax, al
        ; cast t.38.1{r2}(i16), left.3{r1}(u8)
        movzx si, dil
        ; move t.37.1{r1}, t.37.1{r0}
        mov di, ax
        ; call _setCursor@i16@i16[t.37.1{r1}, t.38.1{r2}]
        call _setCursor@i16@i16
        ; const t.39.1{r1}, [string-3]
        lea rdi, [string_3]
        ; call _printString@@u8[t.39.1{r1}]
        call _printString@@u8
        ; call key.1{r0} = _getChar[] -> i16
        call _getChar
        ; 341:4 if key == 27
        ; branch key.1{r0} equals 27: while_65_break, if_72_end
        cmp ax, 27
        je while_65_break
        jmp if_72_end
if_70_then:
        ; const top.4{r8}, 7
        mov bl, 7
        ; const left.4{r0}, 9
        mov al, 9
        ; move left.4{r1}, left.4{r0}
        mov dil, al
        ; addrof memVarAddr{r9}, left.4
        lea r12, [rsp+37]
        ; store [memVarAddr{r9}], left.4{r0}
        mov [r12], al
        ; move top.4{r2}, top.4{r8}
        mov sil, bl
        ; const arg.15.2{r3}, 16
        mov dl, 16
        ; const arg.15.3{r4}, 4
        mov cl, 4
        ; call _drawBox@u8@u8@u8@u8[left.4{r1}, top.4{r2}, arg.15.2{r3}, arg.15.3{r4}]
        call _drawBox@u8@u8@u8@u8
        ; add top.5{r8}, 2
        add bl, 2
        ; load left.4{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; move left.5{r0}, left.4{r1}
        mov al, dil
        ; add left.5{r0}, 2
        add al, 2
        ; cast t.28.1{r1}(i16), top.5{r8}(u8)
        movzx di, bl
        ; cast t.29.1{r2}(i16), left.5{r0}(u8)
        movzx si, al
        ; addrof memVarAddr{r9}, left.5
        lea r12, [rsp+38]
        ; store [memVarAddr{r9}], left.5{r0}
        mov [r12], al
        ; call _setCursor@i16@i16[t.28.1{r1}, t.29.1{r2}]
        call _setCursor@i16@i16
        ; const t.30.1{r1}, [string-2]
        lea rdi, [string_2]
        ; call _printString@@u8[t.30.1{r1}]
        call _printString@@u8
        ; move top.6{r0}, top.5{r8}
        mov al, bl
        ; add top.6{r0}, 1
        add al, 1
        ; load left.5{r1}, [memVarAddr{r9}]
        mov dil, [r12]
        ; add left.6{r1}, 3
        add dil, 3
        ; cast t.31.1{r0}(i16), top.6{r0}(u8)
        movzx ax, al
        ; cast t.32.1{r2}(i16), left.6{r1}(u8)
        movzx si, dil
        ; move t.31.1{r1}, t.31.1{r0}
        mov di, ax
        ; call _setCursor@i16@i16[t.31.1{r1}, t.32.1{r2}]
        call _setCursor@i16@i16
        ; const t.33.1{r1}, [string-3]
        lea rdi, [string_3]
        ; call _printString@@u8[t.33.1{r1}]
        call _printString@@u8
        ; call key.2{r0} = _getChar[] -> i16
        call _getChar
        ; 322:4 if key == 27
        ; branch key.2{r0} equals 27: while_65_break, if_71_end
        cmp ax, 27
        je while_65_break
        jmp if_71_end
if_72_end:
        ; move initialDalekCount.6{r0}, initialDalekCount.2{r8}
        mov al, bl
        ; add initialDalekCount.6{r0}, 4
        add al, 4
        ; 346:4 if initialDalekCount > 40
        ; branch initialDalekCount.6{r0} lteq 40: _main.no_critical_edge_18, if_73_then
        cmp al, 40
        jbe _main.no_critical_edge_18
        jmp if_73_then
if_71_end:
        ; const initialDalekCount.7{r0}, 8
        mov al, 8
        ; move initialDalekCount.2{r8}, initialDalekCount.7{r0}
        mov bl, al
        jmp while_65
_main.no_critical_edge_18:
        ; move initialDalekCount.2{r8}, initialDalekCount.6{r0}
        mov bl, al
        jmp while_65
if_73_then:
        ; const initialDalekCount.8{r0}, 40
        mov al, 40
        ; move initialDalekCount.2{r8}, initialDalekCount.8{r0}
        mov bl, al
while_65:
        ; call _drawOutline[]
        call _drawOutline
        ; call t.18.1{r0} = _randomPos[] -> i16
        call _randomPos
        ; addrof a.19.1{r1}, playerPos
        lea rdi, [var_4]
        ; store [a.19.1{r1}], t.18.1{r0}
        mov [rdi], ax
        ; const t.20.1{r0}, 0
        mov al, 0
        ; addrof a.21.1{r1}, dalekCount
        lea rdi, [var_2]
        ; store [a.21.1{r1}], t.20.1{r0}
        mov [rdi], al
        ; addrof a.23.1{r1}, daleksAlive
        lea rdi, [var_3]
        ; store [a.23.1{r1}], t.22.1{r0}
        mov [rdi], al
        ; move i.1{r0}, initialDalekCount.2{r8}
        mov al, bl
        ; 290:3 for i > 0
        jmp for_66
while_65_break:
        ; const arg.23.0{r1}, 18
        mov di, 18
        ; const arg.23.1{r2}, 0
        mov si, 0
        ; call _setCursor@i16@i16[arg.23.0{r1}, arg.23.1{r2}]
        call _setCursor@i16@i16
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

segment readable writable
        ; variable 0: __random__ (i32/4)
        var_0 rb 4
        ; variable 1: positions[] (i16*/80)
        var_1 rb 80
        ; variable 2: dalekCount (u8/1)
        var_2 rb 1
        ; variable 3: daleksAlive (u8/1)
        var_3 rb 1
        ; variable 4: playerPos (i16/2)
        var_4 rb 2

segment readable
        string_0 db 0x1b, '[', 0x00
        string_1 db 'Dalek', 0x00
        string_2 db 'You', 0x27, 've died :(', 0x00
        string_3 db 'ESC -> exit', 0x00
        string_4 db 'Level finished :)', 0x00

