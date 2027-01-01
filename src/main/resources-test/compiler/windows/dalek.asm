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

        ; void _printUint@u8
        ;   rsp+48: arg number
_printUint@u8:
        sub rsp, 8
        sub rsp, 32
        ; cast t.1.1{r1}(i64), number{r1}(u8)
        movzx rcx, cl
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

        ; i64 _strlen@@u8
        ;   rsp+16: arg str
_strlen@@u8:
        sub rsp, 8
        ; const length.1{r0}, 0
        mov rax, 0
        ; 73:2 for *str != 0
        jmp for_3
for_3_body:
        ; add length.3{r0}, 1
        add rax, 1
        ; add str.2{r1}, 1
        add rcx, 1
for_3:
        ; load t.2.1{r2}, [str.1{r1}]
        mov dl, [rcx]
        ; branch t.2.1{r2} notequals 0: for_3_body
        cmp dl, 0
        jne for_3_body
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

        ; bool _isDalekOrWreckageAt@i16
        ;   rsp+16: arg pos
_isDalekOrWreckageAt@i16:
        sub rsp, 8
        ; const i.1{r0}, 0
        mov al, 0
        ; 35:2 for i < dalekCount
        jmp for_4
for_4_body:
        ; 36:3 if [...] & 32767 == pos
        ; cast t.7.1{r2}(i64), i.2{r0}(u8)
        movzx rdx, al
        ; const t.8.1{r3}, 2
        mov r8, 2
        ; mul t.8.2{r3}, t.7.1{r2}
        imul  r8, rdx
        ; addrof t.6.1{r2}, positions
        lea rdx, [var_3]
        ; add t.6.2{r2}, t.8.2{r3}
        add rdx, r8
        ; load t.5.1{r2}, [t.6.2{r2}]
        mov dx, [rdx]
        ; and t.4.1{r2}, 32767
        and dx, 32767
        ; branch t.4.1{r2} equals pos{r1}: if_5_then
        cmp dx, cx
        je if_5_then
        ; add i.3{r0}, 1
        add al, 1
for_4:
        ; addrof a.2.1{r2}, dalekCount
        lea rdx, [var_4]
        ; load t.3.1{r2}, [a.2.1{r2}]
        mov dl, [rdx]
        ; branch i.2{r0} lt t.3.1{r2}: for_4_body
        cmp al, dl
        jb for_4_body
        ; const {r0}, 0
        mov al, 0
        jmp _isDalekOrWreckageAt@i16_ret
if_5_then:
        ; const {r0}, 1
        mov al, 1
_isDalekOrWreckageAt@i16_ret:
        add rsp, 8
        ret

        ; u8 _posToX@i16
        ;   rsp+16: arg pos
_posToX@i16:
        sub rsp, 8
        ; 44:25 return (u8)
        ; move t.2.1{r0}, pos{r1}
        mov ax, cx
        ; and t.2.1{r0}, 255
        and ax, 255
        ; cast t.1.1{r0}(u8), t.2.1{r0}(i16)
        add rsp, 8
        ret

        ; u8 _posToY@i16
        ;   rsp+16: arg pos
_posToY@i16:
        sub rsp, 8
        ; 48:43 return (u8)
        ; move t.3.1{r0}, pos{r1}
        mov ax, cx
        ; shiftright t.3.1{r0}, 8
        sar ax, 8
        ; and t.2.1{r0}, 127
        and ax, 127
        ; cast t.1.1{r0}(u8), t.2.1{r0}(i16)
        add rsp, 8
        ret

        ; void _setCursor@i16
        ;   rsp+64: arg pos
_setCursor@i16:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; move pos{r6}, pos{r1}
        mov bx, cx
        ; call t.3.1{r0} = _posToY@i16[pos{r1}] -> u8
        call _posToY@i16
        ; cast t.2.1{r0}(i16), t.3.1{r0}(u8)
        movzx ax, al
        ; move t.1.1{r7}, t.2.1{r0}
        mov r12w, ax
        ; add t.1.1{r7}, 2
        add r12w, 2
        ; move pos{r1}, pos{r6}
        mov cx, bx
        ; call t.6.1{r0} = _posToX@i16[pos{r1}] -> u8
        call _posToX@i16
        ; cast t.5.1{r0}(i16), t.6.1{r0}(u8)
        movzx ax, al
        ; move t.4.1{r2}, t.5.1{r0}
        mov dx, ax
        ; add t.4.1{r2}, 1
        add dx, 1
        ; move t.1.1{r1}, t.1.1{r7}
        mov cx, r12w
        ; call _setCursor@i16@i16[t.1.1{r1}, t.4.1{r2}]
        call _setCursor@i16@i16
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; void _drawObject@u8@i16
        ;   rsp+48: arg chr
        ;   rsp+56: arg pos
_drawObject@u8@i16:
        ; save clobbered non-volatile registers
        push rbx
        sub rsp, 32
        ; move chr{r6}, chr{r1}
        mov bl, cl
        ; move pos{r1}, pos{r2}
        mov cx, dx
        ; call _setCursor@i16[pos{r1}]
        call _setCursor@i16
        ; move chr{r1}, chr{r6}
        mov cl, bl
        ; call _printChar@u8[chr{r1}]
        call _printChar@u8
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop rbx
        ret

        ; void _drawBoxLine@u8@u8@u8@u8
        ;   rsp+64: arg firstChar
        ;   rsp+72: arg count
        ;   rsp+80: arg interior
        ;   rsp+88: arg lastChar
_drawBoxLine@u8@u8@u8@u8:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; move count{r6}, count{r2}
        mov bl, dl
        ; addrof memVarAddr{r7}, interior
        lea r12, [rsp+80]
        ; store [memVarAddr{r7}], interior{r3}
        mov [r12], r8b
        ; addrof memVarAddr{r7}, lastChar
        lea r12, [rsp+88]
        ; store [memVarAddr{r7}], lastChar{r4}
        mov [r12], r9b
        ; call _printChar@u8[firstChar{r1}]
        call _printChar@u8
        ; move i.1{r0}, count{r6}
        mov al, bl
        ; 63:2 for i > 0
        jmp for_6
for_6_body:
        ; addrof memVarAddr{r7}, interior
        lea r12, [rsp+80]
        ; load interior{r3}, [memVarAddr{r7}]
        mov r8b, [r12]
        ; move interior{r1}, interior{r3}
        mov cl, r8b
        ; call _printChar@u8[interior{r1}]
        call _printChar@u8
        ; move i.3{r0}, i.2{r6}
        mov al, bl
        ; sub i.3{r0}, 1
        sub al, 1
        ; move i.2{r6}, i.3{r0}
        mov bl, al
for_6:
        ; branch i.2{r6} gt 0: for_6_body
        cmp bl, 0
        ja for_6_body
        ; addrof memVarAddr{r7}, lastChar
        lea r12, [rsp+88]
        ; load lastChar{r4}, [memVarAddr{r7}]
        mov r9b, [r12]
        ; move lastChar{r1}, lastChar{r4}
        mov cl, r9b
        ; call _printChar@u8[lastChar{r1}]
        call _printChar@u8
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; void _drawBox@u8@u8@u8@u8
        ;   rsp+64: arg left
        ;   rsp+72: arg top
        ;   rsp+80: arg width
        ;   rsp+88: arg height
        ;   rsp+48: var top.2
        ;   rsp+49: var h.2
_drawBox@u8@u8@u8@u8:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; move left{r6}, left{r1}
        mov bl, cl
        ; addrof memVarAddr{r7}, width
        lea r12, [rsp+80]
        ; store [memVarAddr{r7}], width{r3}
        mov [r12], r8b
        ; addrof memVarAddr{r7}, height
        lea r12, [rsp+88]
        ; store [memVarAddr{r7}], height{r4}
        mov [r12], r9b
        ; cast t.5.1{r1}(i16), top{r2}(u8)
        movzx cx, dl
        ; addrof memVarAddr{r7}, top
        lea r12, [rsp+72]
        ; store [memVarAddr{r7}], top{r2}
        mov [r12], dl
        ; cast t.6.1{r2}(i16), left{r6}(u8)
        movzx dx, bl
        ; call _setCursor@i16@i16[t.5.1{r1}, t.6.1{r2}]
        call _setCursor@i16@i16
        ; addrof memVarAddr{r7}, width
        lea r12, [rsp+80]
        ; load width{r3}, [memVarAddr{r7}]
        mov r8b, [r12]
        ; move width{r2}, width{r3}
        mov dl, r8b
        ; const arg.1.0{r1}, 43
        mov cl, 43
        ; const arg.1.2{r3}, 45
        mov r8b, 45
        ; const arg.1.3{r4}, 43
        mov r9b, 43
        ; call _drawBoxLine@u8@u8@u8@u8[arg.1.0{r1}, width{r2}, arg.1.2{r3}, arg.1.3{r4}]
        call _drawBoxLine@u8@u8@u8@u8
        ; addrof memVarAddr{r7}, top
        lea r12, [rsp+72]
        ; load top{r2}, [memVarAddr{r7}]
        mov dl, [r12]
        ; move top.1{r0}, top{r2}
        mov al, dl
        ; add top.1{r0}, 1
        add al, 1
        ; addrof memVarAddr{r7}, height
        lea r12, [rsp+88]
        ; load height{r4}, [memVarAddr{r7}]
        mov r9b, [r12]
        ; move h.1{r1}, height{r4}
        mov cl, r9b
        ; 73:2 for h > 0
        ; addrof memVarAddr{r7}, h.2
        lea r12, [rsp+49]
        ; store [memVarAddr{r7}], h.2{r1}
        mov [r12], cl
        jmp for_7
for_7_body:
        ; addrof memVarAddr{r7}, h.2
        lea r12, [rsp+49]
        ; store [memVarAddr{r7}], h.2{r1}
        mov [r12], cl
        ; cast t.7.1{r1}(i16), top.2{r0}(u8)
        movzx cx, al
        ; addrof memVarAddr{r7}, top.2
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], top.2{r0}
        mov [r12], al
        ; cast t.8.1{r2}(i16), left{r6}(u8)
        movzx dx, bl
        ; call _setCursor@i16@i16[t.7.1{r1}, t.8.1{r2}]
        call _setCursor@i16@i16
        ; addrof memVarAddr{r7}, width
        lea r12, [rsp+80]
        ; load width{r3}, [memVarAddr{r7}]
        mov r8b, [r12]
        ; move width{r2}, width{r3}
        mov dl, r8b
        ; const arg.3.0{r1}, 124
        mov cl, 124
        ; const arg.3.2{r3}, 32
        mov r8b, 32
        ; const arg.3.3{r4}, 124
        mov r9b, 124
        ; call _drawBoxLine@u8@u8@u8@u8[arg.3.0{r1}, width{r2}, arg.3.2{r3}, arg.3.3{r4}]
        call _drawBoxLine@u8@u8@u8@u8
        ; addrof memVarAddr{r7}, top.2
        lea r12, [rsp+48]
        ; load top.2{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; add top.3{r0}, 1
        add al, 1
        ; addrof memVarAddr{r7}, h.2
        lea r12, [rsp+49]
        ; load h.2{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; sub h.3{r1}, 1
        sub cl, 1
for_7:
        ; branch h.2{r1} gt 0: for_7_body
        cmp cl, 0
        ja for_7_body
        ; cast t.9.1{r1}(i16), top.2{r0}(u8)
        movzx cx, al
        ; cast t.10.1{r2}(i16), left{r6}(u8)
        movzx dx, bl
        ; call _setCursor@i16@i16[t.9.1{r1}, t.10.1{r2}]
        call _setCursor@i16@i16
        ; addrof memVarAddr{r7}, width
        lea r12, [rsp+80]
        ; load width{r3}, [memVarAddr{r7}]
        mov r8b, [r12]
        ; move width{r2}, width{r3}
        mov dl, r8b
        ; const arg.5.0{r1}, 43
        mov cl, 43
        ; const arg.5.2{r3}, 45
        mov r8b, 45
        ; const arg.5.3{r4}, 43
        mov r9b, 43
        ; call _drawBoxLine@u8@u8@u8@u8[arg.5.0{r1}, width{r2}, arg.5.2{r3}, arg.5.3{r4}]
        call _drawBoxLine@u8@u8@u8@u8
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; void _drawOutline
_drawOutline:
        sub rsp, 8
        sub rsp, 32
        ; const arg.0.0{r1}, 0
        mov cl, 0
        ; const arg.0.1{r2}, 1
        mov dl, 1
        ; const arg.0.2{r3}, 32
        mov r8b, 32
        ; const arg.0.3{r4}, 16
        mov r9b, 16
        ; call _drawBox@u8@u8@u8@u8[arg.0.0{r1}, arg.0.1{r2}, arg.0.2{r3}, arg.0.3{r4}]
        call _drawBox@u8@u8@u8@u8
        add rsp, 32
        add rsp, 8
        ret

        ; i16 _randomPos
_randomPos:
        sub rsp, 8
        sub rsp, 32
        ; call t.1.1{r0} = _random16[] -> i16
        call _random16
        ; and rnd.1{r0}, 511
        and ax, 511
        ; 88:34 return rnd >> 5 << 8 | rnd & 31
        ; move t.4.1{r1}, rnd.1{r0}
        mov cx, ax
        ; shiftright t.4.1{r1}, 5
        sar cx, 5
        ; shiftleft t.3.1{r1}, 8
        sal cx, 8
        ; and t.5.1{r0}, 31
        and ax, 31
        ; or t.2.1{r1}, t.5.1{r0}
        or cx, ax
        ; move t.2.1{r0}, t.2.1{r1}
        mov ax, cx
        add rsp, 32
        add rsp, 8
        ret

        ; u8 _distance@u8@u8
        ;   rsp+16: arg a
        ;   rsp+24: arg b
_distance@u8@u8:
        sub rsp, 8
        ; branch a{r1} gt b{r2}: if_8_then
        cmp cl, dl
        ja if_8_then
        ; 95:11 return a - b
        ; move t.3.1{r0}, a{r1}
        mov al, cl
        ; sub t.3.1{r0}, b{r2}
        sub al, dl
        jmp _distance@u8@u8_ret
if_8_then:
        ; 93:12 return b - a
        ; sub t.2.1{r2}, a{r1}
        sub dl, cl
        ; move t.2.1{r0}, t.2.1{r2}
        mov al, dl
_distance@u8@u8_ret:
        add rsp, 8
        ret

        ; i16 _spawnDalek
        ;   rsp+48: var playerY.1
        ;   rsp+50: var pos.1
        ;   rsp+52: var x.1
        ;   rsp+53: var y.1
_spawnDalek:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; addrof a.5.1{r0}, playerPos
        lea rax, [var_6]
        ; load t.6.1{r1}, [a.5.1{r0}]
        mov cx, [rax]
        ; call playerX.1{r0} = _posToX@i16[t.6.1{r1}] -> u8
        call _posToX@i16
        ; move playerX.1{r6}, playerX.1{r0}
        mov bl, al
        ; addrof a.7.1{r0}, playerPos
        lea rax, [var_6]
        ; load t.8.1{r1}, [a.7.1{r0}]
        mov cx, [rax]
        ; call playerY.1{r0} = _posToY@i16[t.8.1{r1}] -> u8
        call _posToY@i16
        ; addrof memVarAddr{r7}, playerY.1
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], playerY.1{r0}
        mov [r12], al
        ; 101:2 while true
        jmp while_9
if_10_end:
        ; addrof memVarAddr{r7}, pos.1
        lea r12, [rsp+50]
        ; load pos.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; move pos.1{r1}, pos.1{r0}
        mov cx, ax
        ; call x.1{r0} = _posToX@i16[pos.1{r1}] -> u8
        call _posToX@i16
        ; addrof memVarAddr{r7}, x.1
        lea r12, [rsp+52]
        ; store [memVarAddr{r7}], x.1{r0}
        mov [r12], al
        ; addrof memVarAddr{r7}, pos.1
        lea r12, [rsp+50]
        ; load pos.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; move pos.1{r1}, pos.1{r0}
        mov cx, ax
        ; call y.1{r0} = _posToY@i16[pos.1{r1}] -> u8
        call _posToY@i16
        ; addrof memVarAddr{r7}, y.1
        lea r12, [rsp+53]
        ; store [memVarAddr{r7}], y.1{r0}
        mov [r12], al
        ; 109:3 if _distance@u8@u8([ExprVarAccess[varName=playerX, index=0, scope=function, type=u8, varIsArray=false, location=109:15], ExprVarAccess[varName=x, index=3, scope=function, type=u8, varIsArray=false, location=109:24]]) < 2 && _distance@u8@u8([ExprVarAccess[varName=playerY, index=1, scope=function, type=u8, varIsArray=false, location=110:15], ExprVarAccess[varName=y, index=4, scope=function, type=u8, varIsArray=false, location=110:24]]) < 2
        ; move playerX.1{r1}, playerX.1{r6}
        mov cl, bl
        ; addrof memVarAddr{r7}, x.1
        lea r12, [rsp+52]
        ; load x.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; move x.1{r2}, x.1{r0}
        mov dl, al
        ; call t.10.1{r0} = _distance@u8@u8[playerX.1{r1}, x.1{r2}] -> u8
        call _distance@u8@u8
        ; branch t.10.1{r0} gteq 2: if_11_end
        cmp al, 2
        jae if_11_end
        ; addrof memVarAddr{r7}, playerY.1
        lea r12, [rsp+48]
        ; load playerY.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; move playerY.1{r1}, playerY.1{r0}
        mov cl, al
        ; addrof memVarAddr{r7}, y.1
        lea r12, [rsp+53]
        ; load y.1{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; move y.1{r2}, y.1{r0}
        mov dl, al
        ; call t.11.1{r0} = _distance@u8@u8[playerY.1{r1}, y.1{r2}] -> u8
        call _distance@u8@u8
        ; branch t.11.1{r0} gteq 2: if_11_end, while_9
        cmp al, 2
        jae if_11_end
while_9:
        ; call pos.1{r0} = _randomPos[] -> i16
        call _randomPos
        ; 103:3 if _isDalekOrWreckageAt@i16([ExprVarAccess[varName=pos, index=2, scope=function, type=i16, varIsArray=false, location=103:26]])
        ; move pos.1{r1}, pos.1{r0}
        mov cx, ax
        ; addrof memVarAddr{r7}, pos.1
        lea r12, [rsp+50]
        ; store [memVarAddr{r7}], pos.1{r0}
        mov [r12], ax
        ; call t.9.1{r0} = _isDalekOrWreckageAt@i16[pos.1{r1}] -> bool
        call _isDalekOrWreckageAt@i16
        ; branch t.9.1{r0} notequals 0: while_9, if_10_end
        cmp al, 0
        jne while_9
        jmp if_10_end
if_11_end:
        ; addrof a.14.1{r0}, dalekCount
        lea rax, [var_4]
        ; load t.15.1{r0}, [a.14.1{r0}]
        mov al, [rax]
        ; cast t.13.1{r0}(i64), t.15.1{r0}(u8)
        movzx rax, al
        ; const t.16.1{r1}, 2
        mov rcx, 2
        ; mul t.16.2{r1}, t.13.1{r0}
        imul  rcx, rax
        ; addrof t.12.1{r0}, positions
        lea rax, [var_3]
        ; add t.12.2{r0}, t.16.2{r1}
        add rax, rcx
        ; addrof memVarAddr{r7}, pos.1
        lea r12, [rsp+50]
        ; load pos.1{r1}, [memVarAddr{r7}]
        mov cx, [r12]
        ; store [t.12.2{r0}], pos.1{r1}
        mov [rax], cx
        ; addrof a.18.1{r0}, dalekCount
        lea rax, [var_4]
        ; load t.19.1{r0}, [a.18.1{r0}]
        mov al, [rax]
        ; add t.17.1{r0}, 1
        add al, 1
        ; addrof a.20.1{r2}, dalekCount
        lea rdx, [var_4]
        ; store [a.20.1{r2}], t.17.1{r0}
        mov [rdx], al
        ; addrof a.22.1{r0}, daleksAlive
        lea rax, [var_5]
        ; load t.23.1{r0}, [a.22.1{r0}]
        mov al, [rax]
        ; add t.21.1{r0}, 1
        add al, 1
        ; addrof a.24.1{r2}, daleksAlive
        lea rdx, [var_5]
        ; store [a.24.1{r2}], t.21.1{r0}
        mov [rdx], al
        ; 116:10 return pos
        ; move pos.1{r0}, pos.1{r1}
        mov ax, cx
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; bool _movePlayer
        ;   rsp+48: var pos.1
        ;   rsp+50: var x.1
_movePlayer:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; addrof a.4.1{r0}, playerPos
        lea rax, [var_6]
        ; load t.5.1{r2}, [a.4.1{r0}]
        mov dx, [rax]
        ; const arg.0.0{r1}, 64
        mov cl, 64
        ; call _drawObject@u8@i16[arg.0.0{r1}, t.5.1{r2}]
        call _drawObject@u8@i16
        ; addrof a.6.1{r0}, playerPos
        lea rax, [var_6]
        ; load t.7.1{r1}, [a.6.1{r0}]
        mov cx, [rax]
        ; call _setCursor@i16[t.7.1{r1}]
        call _setCursor@i16
        ; 125:2 while true
        jmp while_13
if_14_end:
        ; branch key.1{r6} gteq 97: and_16
        cmp bx, 97
        jge and_16
        ; move key.2{r0}, key.1{r6}
        mov ax, bx
        jmp if_15_end
and_16:
        ; branch key.1{r6} lteq 122: if_15_then
        cmp bx, 122
        jle if_15_then
        ; move key.2{r0}, key.1{r6}
        mov ax, bx
        jmp if_15_end
if_15_then:
        ; move key.3{r0}, key.1{r6}
        mov ax, bx
        ; sub key.3{r0}, 32
        sub ax, 32
if_15_end:
        ; branch key.2{r0} equals 89: if_17_then
        cmp ax, 89
        je if_17_then
        ; move key.4{r6}, key.2{r0}
        mov bx, ax
        jmp if_17_end
if_17_then:
        ; const key.5{r0}, 90
        mov ax, 90
        ; move key.4{r6}, key.5{r0}
        mov bx, ax
if_17_end:
        ; branch key.4{r6} equals 83: if_18_then
        cmp bx, 83
        je if_18_then
        ; addrof a.8.1{r0}, playerPos
        lea rax, [var_6]
        ; load pos.1{r0}, [a.8.1{r0}]
        mov ax, [rax]
        ; move pos.1{r1}, pos.1{r0}
        mov cx, ax
        ; addrof memVarAddr{r7}, pos.1
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], pos.1{r0}
        mov [r12], ax
        ; call x.1{r0} = _posToX@i16[pos.1{r1}] -> u8
        call _posToX@i16
        ; addrof memVarAddr{r7}, x.1
        lea r12, [rsp+50]
        ; store [memVarAddr{r7}], x.1{r0}
        mov [r12], al
        ; addrof memVarAddr{r7}, pos.1
        lea r12, [rsp+48]
        ; load pos.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; move pos.1{r1}, pos.1{r0}
        mov cx, ax
        ; call y.1{r0} = _posToY@i16[pos.1{r1}] -> u8
        call _posToY@i16
        ; 145:3 if x > 0 && key == 81 || key == 65 || key == 90
        ; addrof memVarAddr{r7}, x.1
        lea r12, [rsp+50]
        ; load x.1{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; branch x.1{r1} gt 0: and_20
        cmp cl, 0
        ja and_20
        ; addrof memVarAddr{r7}, pos.1
        lea r12, [rsp+48]
        ; load pos.1{r2}, [memVarAddr{r7}]
        mov dx, [r12]
        jmp if_19_end
and_20:
        ; addrof memVarAddr{r7}, pos.1
        lea r12, [rsp+48]
        ; load pos.1{r2}, [memVarAddr{r7}]
        mov dx, [r12]
        ; branch key.4{r6} equals 81: if_19_then
        cmp bx, 81
        je if_19_then
        ; branch key.4{r6} equals 65: if_19_then
        cmp bx, 65
        je if_19_then
        ; branch key.4{r6} notequals 90: if_19_end, if_19_then
        cmp bx, 90
        jne if_19_end
if_19_then:
        ; sub pos.5{r2}, 1
        sub dx, 1
if_19_end:
        ; branch x.1{r1} lt 31: and_24
        cmp cl, 31
        jb and_24
        ; move pos.4{r1}, pos.2{r2}
        mov cx, dx
        jmp if_23_end
and_24:
        ; branch key.4{r6} equals 69: if_23_then
        cmp bx, 69
        je if_23_then
        ; branch key.4{r6} equals 68: if_23_then
        cmp bx, 68
        je if_23_then
        ; branch key.4{r6} equals 67: if_23_then
        cmp bx, 67
        je if_23_then
        ; move pos.4{r1}, pos.2{r2}
        mov cx, dx
        jmp if_23_end
if_23_then:
        ; move pos.8{r1}, pos.2{r2}
        mov cx, dx
        ; add pos.8{r1}, 1
        add cx, 1
if_23_end:
        ; branch y.1{r0} lteq 0: if_27_end
        cmp al, 0
        jbe if_27_end
        ; branch key.4{r6} equals 81: if_27_then
        cmp bx, 81
        je if_27_then
        ; branch key.4{r6} equals 87: if_27_then
        cmp bx, 87
        je if_27_then
        ; branch key.4{r6} notequals 69: if_27_end, if_27_then
        cmp bx, 69
        jne if_27_end
if_27_then:
        ; sub pos.11{r1}, 256
        sub cx, 256
if_27_end:
        ; branch y.1{r0} lt 15: and_32
        cmp al, 15
        jb and_32
        ; move pos.10{r0}, pos.7{r1}
        mov ax, cx
        jmp if_31_end
and_32:
        ; branch key.4{r6} equals 90: if_31_then
        cmp bx, 90
        je if_31_then
        ; branch key.4{r6} equals 88: if_31_then
        cmp bx, 88
        je if_31_then
        ; branch key.4{r6} equals 67: if_31_then
        cmp bx, 67
        je if_31_then
        ; move pos.10{r0}, pos.7{r1}
        mov ax, cx
        jmp if_31_end
if_31_then:
        ; move pos.14{r0}, pos.7{r1}
        mov ax, cx
        ; add pos.14{r0}, 256
        add ax, 256
if_31_end:
        ; branch key.4{r6} equals 84: while_36
        cmp bx, 84
        je while_36
        ; move pos.13{r6}, pos.10{r0}
        mov bx, ax
        jmp if_35_end
if_37_end:
        ; 164:5 if _isDalekOrWreckageAt@i16([ExprVarAccess[varName=pos, index=1, scope=function, type=i16, varIsArray=false, location=164:28]])
        ; move pos.15{r1}, pos.15{r6}
        mov cx, bx
        ; call t.11.1{r0} = _isDalekOrWreckageAt@i16[pos.15{r1}] -> bool
        call _isDalekOrWreckageAt@i16
        ; branch t.11.1{r0} equals 0: if_35_end, while_36
        cmp al, 0
        je if_35_end
while_36:
        ; call pos.15{r0} = _randomPos[] -> i16
        call _randomPos
        ; move pos.15{r6}, pos.15{r0}
        mov bx, ax
        ; 160:5 if pos == playerPos
        ; addrof a.9.1{r0}, playerPos
        lea rax, [var_6]
        ; load t.10.1{r0}, [a.9.1{r0}]
        mov ax, [rax]
        ; branch pos.15{r6} equals t.10.1{r0}: while_36, if_37_end
        cmp bx, ax
        je while_36
        jmp if_37_end
if_35_end:
        ; 172:3 if pos == playerPos
        ; addrof a.12.1{r0}, playerPos
        lea rax, [var_6]
        ; load t.13.1{r0}, [a.12.1{r0}]
        mov ax, [rax]
        ; branch pos.13{r6} equals t.13.1{r0}: while_13
        cmp bx, ax
        je while_13
        ; 176:3 if _isDalekOrWreckageAt@i16([ExprVarAccess[varName=pos, index=1, scope=function, type=i16, varIsArray=false, location=176:26]])
        ; move pos.13{r1}, pos.13{r6}
        mov cx, bx
        ; call t.14.1{r0} = _isDalekOrWreckageAt@i16[pos.13{r1}] -> bool
        call _isDalekOrWreckageAt@i16
        ; branch t.14.1{r0} equals 0: if_40_end, while_13
        cmp al, 0
        je if_40_end
while_13:
        ; call key.1{r0} = _getChar[] -> i16
        call _getChar
        ; move key.1{r6}, key.1{r0}
        mov bx, ax
        ; 127:3 if key == 27
        ; branch key.1{r6} notequals 27: if_14_end
        cmp bx, 27
        jne if_14_end
        ; const {r0}, 0
        mov al, 0
        jmp _movePlayer_ret
if_18_then:
        ; const {r0}, 1
        mov al, 1
        jmp _movePlayer_ret
if_40_end:
        ; addrof a.15.1{r1}, playerPos
        lea rcx, [var_6]
        ; load t.16.1{r2}, [a.15.1{r1}]
        mov dx, [rcx]
        ; const arg.8.0{r1}, 32
        mov cl, 32
        ; call _drawObject@u8@i16[arg.8.0{r1}, t.16.1{r2}]
        call _drawObject@u8@i16
        ; move t.17.1{r0}, pos.13{r6}
        mov ax, bx
        ; addrof a.18.1{r1}, playerPos
        lea rcx, [var_6]
        ; store [a.18.1{r1}], t.17.1{r0}
        mov [rcx], ax
        ; move pos.13{r2}, pos.13{r6}
        mov dx, bx
        ; const arg.9.0{r1}, 64
        mov cl, 64
        ; call _drawObject@u8@i16[arg.9.0{r1}, pos.13{r2}]
        call _drawObject@u8@i16
        ; const {r0}, 1
        mov al, 1
_movePlayer_ret:
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; void _detectCollisions
        ;   rsp+48: var j.2
        ;   rsp+50: var pos1.3
        ;   rsp+52: var pos1.4
_detectCollisions:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; const i.1{r0}, 0
        mov al, 0
        ; 190:2 for i < dalekCount
        ; move i.2{r6}, i.1{r0}
        mov bl, al
        jmp for_41
for_41_body:
        ; cast t.9.1{r0}(i64), i.2{r6}(u8)
        movzx rax, bl
        ; const t.10.1{r1}, 2
        mov rcx, 2
        ; mul t.10.2{r1}, t.9.1{r0}
        imul  rcx, rax
        ; addrof t.8.1{r0}, positions
        lea rax, [var_3]
        ; add t.8.2{r0}, t.10.2{r1}
        add rax, rcx
        ; load pos1.1{r0}, [t.8.2{r0}]
        mov ax, [rax]
        ; move j.1{r1}, i.2{r6}
        mov cl, bl
        ; add j.1{r1}, 1
        add cl, 1
        ; 192:3 for j < dalekCount
        jmp for_42
for_42_body:
        ; cast t.14.1{r2}(i64), j.2{r1}(u8)
        movzx rdx, cl
        ; const t.15.1{r3}, 2
        mov r8, 2
        ; mul t.15.2{r3}, t.14.1{r2}
        imul  r8, rdx
        ; addrof t.13.1{r2}, positions
        lea rdx, [var_3]
        ; add t.13.2{r2}, t.15.2{r3}
        add rdx, r8
        ; load pos2.1{r2}, [t.13.2{r2}]
        mov dx, [rdx]
        ; move t.16.1{r3}, pos1.2{r0}
        mov r8w, ax
        ; xor t.16.1{r3}, pos2.1{r2}
        xor r8w, dx
        ; and result.1{r3}, 32767
        and r8w, 32767
        ; 195:4 if result != 0
        ; branch result.1{r3} equals 0: if_43_end
        cmp r8w, 0
        je if_43_end
        ; addrof memVarAddr{r7}, j.2
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], j.2{r1}
        mov [r12], cl
        jmp for_42_continue
if_43_end:
        ; 199:4 if pos1 & -32768 == 0
        ; move t.17.1{r3}, pos1.2{r0}
        mov r8w, ax
        ; and t.17.1{r3}, -32768
        and r8w, -32768
        ; branch t.17.1{r3} notequals 0: if_44_end
        cmp r8w, 0
        jne if_44_end
        ; or pos1.5{r0}, -32768
        or ax, -32768
        ; cast t.19.1{r3}(i64), i.2{r6}(u8)
        movzx r8, bl
        ; const t.20.1{r4}, 2
        mov r9, 2
        ; mul t.20.2{r4}, t.19.1{r3}
        imul  r9, r8
        ; addrof t.18.1{r3}, positions
        lea r8, [var_3]
        ; add t.18.2{r3}, t.20.2{r4}
        add r8, r9
        ; store [t.18.2{r3}], pos1.5{r0}
        mov [r8], ax
        ; addrof a.22.1{r3}, daleksAlive
        lea r8, [var_5]
        ; load t.23.1{r3}, [a.22.1{r3}]
        mov r8b, [r8]
        ; sub t.21.1{r3}, 1
        sub r8b, 1
        ; addrof a.24.1{r4}, daleksAlive
        lea r9, [var_5]
        ; store [a.24.1{r4}], t.21.1{r3}
        mov [r9], r8b
if_44_end:
        ; 204:4 if pos2 & -32768 == 0
        ; move t.25.1{r3}, pos2.1{r2}
        mov r8w, dx
        ; and t.25.1{r3}, -32768
        and r8w, -32768
        ; branch t.25.1{r3} equals 0: if_45_then
        cmp r8w, 0
        je if_45_then
        ; addrof memVarAddr{r7}, j.2
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], j.2{r1}
        mov [r12], cl
        jmp if_45_end
if_45_then:
        ; or pos2.3{r2}, -32768
        or dx, -32768
        ; cast t.27.1{r3}(i64), j.2{r1}(u8)
        movzx r8, cl
        ; addrof memVarAddr{r7}, j.2
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], j.2{r1}
        mov [r12], cl
        ; const t.28.1{r1}, 2
        mov rcx, 2
        ; mul t.28.2{r1}, t.27.1{r3}
        imul  rcx, r8
        ; addrof t.26.1{r3}, positions
        lea r8, [var_3]
        ; add t.26.2{r3}, t.28.2{r1}
        add r8, rcx
        ; store [t.26.2{r3}], pos2.3{r2}
        mov [r8], dx
        ; addrof a.30.1{r1}, daleksAlive
        lea rcx, [var_5]
        ; load t.31.1{r1}, [a.30.1{r1}]
        mov cl, [rcx]
        ; sub t.29.1{r1}, 1
        sub cl, 1
        ; addrof a.32.1{r2}, daleksAlive
        lea rdx, [var_5]
        ; store [a.32.1{r2}], t.29.1{r1}
        mov [rdx], cl
if_45_end:
        ; move pos.1{r2}, pos1.4{r0}
        mov dx, ax
        ; and pos.1{r2}, 32767
        and dx, 32767
        ; 210:4 if pos != playerPos
        ; addrof a.33.1{r1}, playerPos
        lea rcx, [var_6]
        ; load t.34.1{r1}, [a.33.1{r1}]
        mov cx, [rcx]
        ; branch pos.1{r2} notequals t.34.1{r1}: if_46_then
        cmp dx, cx
        jne if_46_then
        ; addrof memVarAddr{r7}, pos1.3
        lea r12, [rsp+50]
        ; store [memVarAddr{r7}], pos1.3{r0}
        mov [r12], ax
        jmp for_42_continue
if_46_then:
        ; addrof memVarAddr{r7}, pos1.4
        lea r12, [rsp+52]
        ; store [memVarAddr{r7}], pos1.4{r0}
        mov [r12], ax
        ; const arg.0.0{r1}, 59
        mov cl, 59
        ; call _drawObject@u8@i16[arg.0.0{r1}, pos.1{r2}]
        call _drawObject@u8@i16
        ; load pos1.4{r0}, [memVarAddr{r7}]
        mov ax, [r12]
for_42_continue:
        ; addrof memVarAddr{r7}, j.2
        lea r12, [rsp+48]
        ; load j.2{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; add j.4{r1}, 1
        add cl, 1
for_42:
        ; addrof a.11.1{r2}, dalekCount
        lea rdx, [var_4]
        ; load t.12.1{r2}, [a.11.1{r2}]
        mov dl, [rdx]
        ; branch j.2{r1} lt t.12.1{r2}: for_42_body
        cmp cl, dl
        jb for_42_body
        ; move i.4{r0}, i.2{r6}
        mov al, bl
        ; add i.4{r0}, 1
        add al, 1
        ; move i.2{r6}, i.4{r0}
        mov bl, al
for_41:
        ; addrof a.6.1{r0}, dalekCount
        lea rax, [var_4]
        ; load t.7.1{r0}, [a.6.1{r0}]
        mov al, [rax]
        ; branch i.2{r6} lt t.7.1{r0}: for_41_body
        cmp bl, al
        jb for_41_body
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 8
        ret

        ; void _hideAllDaleks
_hideAllDaleks:
        ; save clobbered non-volatile registers
        push rbx
        sub rsp, 32
        ; const i.1{r0}, 0
        mov al, 0
        ; 218:2 for i < dalekCount
        ; move i.2{r6}, i.1{r0}
        mov bl, al
        jmp for_47
for_47_body:
        ; cast t.5.1{r0}(i64), i.2{r6}(u8)
        movzx rax, bl
        ; const t.6.1{r1}, 2
        mov rcx, 2
        ; mul t.6.2{r1}, t.5.1{r0}
        imul  rcx, rax
        ; addrof t.4.1{r0}, positions
        lea rax, [var_3]
        ; add t.4.2{r0}, t.6.2{r1}
        add rax, rcx
        ; load pos.1{r2}, [t.4.2{r0}]
        mov dx, [rax]
        ; 220:3 if pos & -32768 != 0
        ; move t.7.1{r0}, pos.1{r2}
        mov ax, dx
        ; and t.7.1{r0}, -32768
        and ax, -32768
        ; branch t.7.1{r0} notequals 0: for_47_continue
        cmp ax, 0
        jne for_47_continue
        ; const arg.0.0{r1}, 32
        mov cl, 32
        ; call _drawObject@u8@i16[arg.0.0{r1}, pos.1{r2}]
        call _drawObject@u8@i16
for_47_continue:
        ; move i.4{r0}, i.2{r6}
        mov al, bl
        ; add i.4{r0}, 1
        add al, 1
        ; move i.2{r6}, i.4{r0}
        mov bl, al
for_47:
        ; addrof a.2.1{r0}, dalekCount
        lea rax, [var_4]
        ; load t.3.1{r0}, [a.2.1{r0}]
        mov al, [rax]
        ; branch i.2{r6} lt t.3.1{r0}: for_47_body
        cmp bl, al
        jb for_47_body
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop rbx
        ret

        ; bool _moveDaleks
        ;   rsp+48: var playerY.1
        ;   rsp+49: var alive.2
        ;   rsp+50: var i.2
        ;   rsp+52: var pos.1
        ;   rsp+54: var alive.3
        ;   rsp+55: var x.1
        ;   rsp+56: var pos.6
        ;   rsp+58: var alive.6
_moveDaleks:
        sub rsp, 24
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; call _hideAllDaleks[]
        call _hideAllDaleks
        ; addrof a.7.1{r0}, playerPos
        lea rax, [var_6]
        ; load t.8.1{r1}, [a.7.1{r0}]
        mov cx, [rax]
        ; call playerX.1{r0} = _posToX@i16[t.8.1{r1}] -> u8
        call _posToX@i16
        ; move playerX.1{r6}, playerX.1{r0}
        mov bl, al
        ; addrof a.9.1{r0}, playerPos
        lea rax, [var_6]
        ; load t.10.1{r1}, [a.9.1{r0}]
        mov cx, [rax]
        ; call playerY.1{r0} = _posToY@i16[t.10.1{r1}] -> u8
        call _posToY@i16
        ; addrof memVarAddr{r7}, playerY.1
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], playerY.1{r0}
        mov [r12], al
        ; const alive.1{r0}, 1
        mov al, 1
        ; const i.1{r1}, 0
        mov cl, 0
        ; 235:2 for i < dalekCount
        ; addrof memVarAddr{r7}, alive.2
        lea r12, [rsp+49]
        ; store [memVarAddr{r7}], alive.2{r0}
        mov [r12], al
        jmp for_49
for_49_body:
        ; addrof memVarAddr{r7}, alive.2
        lea r12, [rsp+49]
        ; load alive.2{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; cast t.14.1{r2}(i64), i.2{r1}(u8)
        movzx rdx, cl
        ; addrof memVarAddr{r7}, i.2
        lea r12, [rsp+50]
        ; store [memVarAddr{r7}], i.2{r1}
        mov [r12], cl
        ; const t.15.1{r1}, 2
        mov rcx, 2
        ; mul t.15.2{r1}, t.14.1{r2}
        imul  rcx, rdx
        ; addrof t.13.1{r2}, positions
        lea rdx, [var_3]
        ; add t.13.2{r2}, t.15.2{r1}
        add rdx, rcx
        ; load pos.1{r2}, [t.13.2{r2}]
        mov dx, [rdx]
        ; 237:3 if pos & -32768 != 0
        ; move t.16.1{r1}, pos.1{r2}
        mov cx, dx
        ; and t.16.1{r1}, -32768
        and cx, -32768
        ; branch t.16.1{r1} equals 0: if_50_end
        cmp cx, 0
        je if_50_end
        ; addrof memVarAddr{r7}, alive.3
        lea r12, [rsp+54]
        ; store [memVarAddr{r7}], alive.3{r0}
        mov [r12], al
        jmp for_49_continue
if_50_end:
        ; addrof memVarAddr{r7}, alive.2
        lea r12, [rsp+49]
        ; store [memVarAddr{r7}], alive.2{r0}
        mov [r12], al
        ; move pos.1{r1}, pos.1{r2}
        mov cx, dx
        ; addrof memVarAddr{r7}, pos.1
        lea r12, [rsp+52]
        ; store [memVarAddr{r7}], pos.1{r2}
        mov [r12], dx
        ; call x.1{r0} = _posToX@i16[pos.1{r1}] -> u8
        call _posToX@i16
        ; addrof memVarAddr{r7}, x.1
        lea r12, [rsp+55]
        ; store [memVarAddr{r7}], x.1{r0}
        mov [r12], al
        ; addrof memVarAddr{r7}, pos.1
        lea r12, [rsp+52]
        ; load pos.1{r0}, [memVarAddr{r7}]
        mov ax, [r12]
        ; move pos.1{r1}, pos.1{r0}
        mov cx, ax
        ; call y.1{r0} = _posToY@i16[pos.1{r1}] -> u8
        call _posToY@i16
        ; 243:3 if x < playerX
        ; addrof memVarAddr{r7}, x.1
        lea r12, [rsp+55]
        ; load x.1{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; branch x.1{r1} lt playerX.1{r6}: if_51_then
        cmp cl, bl
        jb if_51_then
        ; branch x.1{r1} lteq playerX.1{r6}: _moveDaleks.no_critical_edge_22, if_52_then
        cmp cl, bl
        jbe _moveDaleks.no_critical_edge_22
        jmp if_52_then
if_51_then:
        ; addrof memVarAddr{r7}, pos.1
        lea r12, [rsp+52]
        ; load pos.1{r1}, [memVarAddr{r7}]
        mov cx, [r12]
        ; add pos.2{r1}, 1
        add cx, 1
        jmp if_51_end
_moveDaleks.no_critical_edge_22:
        ; addrof memVarAddr{r7}, pos.1
        lea r12, [rsp+52]
        ; load pos.1{r1}, [memVarAddr{r7}]
        mov cx, [r12]
        jmp if_51_end
if_52_then:
        ; addrof memVarAddr{r7}, pos.1
        lea r12, [rsp+52]
        ; load pos.1{r1}, [memVarAddr{r7}]
        mov cx, [r12]
        ; sub pos.4{r1}, 1
        sub cx, 1
if_51_end:
        ; addrof memVarAddr{r7}, playerY.1
        lea r12, [rsp+48]
        ; load playerY.1{r2}, [memVarAddr{r7}]
        mov dl, [r12]
        ; branch y.1{r0} lt playerY.1{r2}: if_53_then
        cmp al, dl
        jb if_53_then
        ; branch y.1{r0} lteq playerY.1{r2}: _moveDaleks.no_critical_edge_23, if_54_then
        cmp al, dl
        jbe _moveDaleks.no_critical_edge_23
        jmp if_54_then
if_53_then:
        ; addrof memVarAddr{r7}, playerY.1
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], playerY.1{r2}
        mov [r12], dl
        ; move pos.5{r0}, pos.3{r1}
        mov ax, cx
        ; add pos.5{r0}, 256
        add ax, 256
        jmp if_53_end
_moveDaleks.no_critical_edge_23:
        ; addrof memVarAddr{r7}, playerY.1
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], playerY.1{r2}
        mov [r12], dl
        ; move pos.6{r0}, pos.3{r1}
        mov ax, cx
        jmp if_53_end
if_54_then:
        ; addrof memVarAddr{r7}, playerY.1
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], playerY.1{r2}
        mov [r12], dl
        ; move pos.7{r0}, pos.3{r1}
        mov ax, cx
        ; sub pos.7{r0}, 256
        sub ax, 256
if_53_end:
        ; addrof memVarAddr{r7}, i.2
        lea r12, [rsp+50]
        ; load i.2{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; cast t.18.1{r2}(i64), i.2{r1}(u8)
        movzx rdx, cl
        ; const t.19.1{r1}, 2
        mov rcx, 2
        ; mul t.19.2{r1}, t.18.1{r2}
        imul  rcx, rdx
        ; addrof t.17.1{r2}, positions
        lea rdx, [var_3]
        ; add t.17.2{r2}, t.19.2{r1}
        add rdx, rcx
        ; store [t.17.2{r2}], pos.6{r0}
        mov [rdx], ax
        ; 258:3 if pos == playerPos
        ; addrof a.20.1{r1}, playerPos
        lea rcx, [var_6]
        ; load t.21.1{r1}, [a.20.1{r1}]
        mov cx, [rcx]
        ; branch pos.6{r0} equals t.21.1{r1}: if_55_then
        cmp ax, cx
        je if_55_then
        ; move pos.6{r2}, pos.6{r0}
        mov dx, ax
        ; const arg.5.0{r1}, 65
        mov cl, 65
        ; call _drawObject@u8@i16[arg.5.0{r1}, pos.6{r2}]
        call _drawObject@u8@i16
        ; addrof memVarAddr{r7}, alive.2
        lea r12, [rsp+49]
        ; load alive.2{r0}, [memVarAddr{r7}]
        mov al, [r12]
        jmp for_49_continue
if_55_then:
        ; addrof memVarAddr{r7}, pos.6
        lea r12, [rsp+56]
        ; store [memVarAddr{r7}], pos.6{r0}
        mov [r12], ax
        ; addrof memVarAddr{r7}, alive.2
        lea r12, [rsp+49]
        ; load alive.2{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; branch alive.2{r0} notequals 0: if_56_then
        cmp al, 0
        jne if_56_then
        ; addrof memVarAddr{r7}, alive.3
        lea r12, [rsp+54]
        ; store [memVarAddr{r7}], alive.3{r0}
        mov [r12], al
        jmp for_49_continue
if_56_then:
        ; const alive.6{r0}, 0
        mov al, 0
        ; addrof memVarAddr{r7}, alive.6
        lea r12, [rsp+58]
        ; store [memVarAddr{r7}], alive.6{r0}
        mov [r12], al
        ; addrof memVarAddr{r7}, pos.6
        lea r12, [rsp+56]
        ; load pos.6{r2}, [memVarAddr{r7}]
        mov dx, [r12]
        ; const arg.6.0{r1}, 43
        mov cl, 43
        ; call _drawObject@u8@i16[arg.6.0{r1}, pos.6{r2}]
        call _drawObject@u8@i16
        ; addrof memVarAddr{r7}, alive.6
        lea r12, [rsp+58]
        ; load alive.6{r0}, [memVarAddr{r7}]
        mov al, [r12]
for_49_continue:
        ; addrof memVarAddr{r7}, i.2
        lea r12, [rsp+50]
        ; load i.2{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; add i.4{r1}, 1
        add cl, 1
        ; addrof memVarAddr{r7}, alive.2
        lea r12, [rsp+49]
        ; store [memVarAddr{r7}], alive.2{r0}
        mov [r12], al
for_49:
        ; addrof a.11.1{r0}, dalekCount
        lea rax, [var_4]
        ; load t.12.1{r0}, [a.11.1{r0}]
        mov al, [rax]
        ; branch i.2{r1} lt t.12.1{r0}: for_49_body
        cmp cl, al
        jb for_49_body
        ; call _detectCollisions[]
        call _detectCollisions
        ; 270:15 return alive && daleksAlive > 0
        ; 270:15 logic and
        ; addrof memVarAddr{r7}, alive.2
        lea r12, [rsp+49]
        ; load alive.2{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; branch t.22.1{r0} equals 0: _moveDaleks_ret
        cmp al, 0
        je _moveDaleks_ret
        ; addrof a.23.1{r0}, daleksAlive
        lea rax, [var_5]
        ; load t.24.1{r0}, [a.23.1{r0}]
        mov al, [rax]
        ; gt t.22.3{r0}, t.24.1{r0}, 0
        cmp al, 0
        seta al
_moveDaleks_ret:
        add rsp, 32
        ; restore clobbered non-volatile registers
        pop r12
        pop rbx
        add rsp, 24
        ret

        ; void _printDaleksLeft
_printDaleksLeft:
        sub rsp, 8
        sub rsp, 32
        ; const arg.0.0{r1}, 0
        mov cx, 0
        ; const arg.0.1{r2}, 20
        mov dx, 20
        ; call _setCursor@i16@i16[arg.0.0{r1}, arg.0.1{r2}]
        call _setCursor@i16@i16
        ; addrof a.0.1{r0}, daleksAlive
        lea rax, [var_5]
        ; load t.1.1{r1}, [a.0.1{r0}]
        mov cl, [rax]
        ; call _printUint@u8[t.1.1{r1}]
        call _printUint@u8
        ; const arg.2.0{r1}, 32
        mov cl, 32
        ; call _printChar@u8[arg.2.0{r1}]
        call _printChar@u8
        add rsp, 32
        add rsp, 8
        ret

        ; void _main
        ;   rsp+48: var i.2
        ;   rsp+49: var top.1
        ;   rsp+50: var left.2
        ;   rsp+51: var top.2
        ;   rsp+52: var left.3
        ;   rsp+53: var left.5
        ;   rsp+54: var left.6
_main:
        sub rsp, 8
        ; save clobbered non-volatile registers
        push rbx
        push r12
        sub rsp, 32
        ; begin initialize global variables
        ; const t.10.1{r0}, 0
        mov al, 0
        ; addrof a.11.1{r1}, nonBlockingExtended
        lea rcx, [var_0]
        ; store [a.11.1{r1}], t.10.1{r0}
        mov [rcx], al
        ; const t.12.1{r0}, 0
        mov al, 0
        ; addrof a.13.1{r1}, nonBlockingPrefix
        lea rcx, [var_1]
        ; store [a.13.1{r1}], t.12.1{r0}
        mov [rcx], al
        ; const t.14.1{r0}, 0
        mov eax, 0
        ; addrof a.15.1{r1}, __random__
        lea rcx, [var_2]
        ; store [a.15.1{r1}], t.14.1{r0}
        mov [rcx], eax
        ; const t.16.1{r0}, 0
        mov al, 0
        ; addrof a.17.1{r1}, dalekCount
        lea rcx, [var_4]
        ; store [a.17.1{r1}], t.16.1{r0}
        mov [rcx], al
        ; addrof a.19.1{r1}, daleksAlive
        lea rcx, [var_5]
        ; store [a.19.1{r1}], t.18.1{r0}
        mov [rcx], al
        ; const t.20.1{r0}, 0
        mov ax, 0
        ; addrof a.21.1{r1}, playerPos
        lea rcx, [var_6]
        ; store [a.21.1{r1}], t.20.1{r0}
        mov [rcx], ax
        ; end initialize global variables
        ; const arg.0.0{r1}, 7439742
        mov ecx, 7439742
        ; call _initRandom@i32[arg.0.0{r1}]
        call _initRandom@i32
        ; const arg.1.0{r1}, 12
        mov cl, 12
        ; call _printChar@u8[arg.1.0{r1}]
        call _printChar@u8
        ; const t.22.1{r1}, [string-0]
        lea rcx, [string_0]
        ; call _printString@@u8[t.22.1{r1}]
        call _printString@@u8
        ; const left.1{r6}, 35
        mov bx, 35
        ; move left.1{r2}, left.1{r6}
        mov dx, bx
        ; const arg.3.0{r1}, 2
        mov cx, 2
        ; call _setCursor@i16@i16[arg.3.0{r1}, left.1{r2}]
        call _setCursor@i16@i16
        ; const t.23.1{r1}, [string-1]
        lea rcx, [string_1]
        ; call _printString@@u8[t.23.1{r1}]
        call _printString@@u8
        ; move left.1{r2}, left.1{r6}
        mov dx, bx
        ; const arg.5.0{r1}, 3
        mov cx, 3
        ; call _setCursor@i16@i16[arg.5.0{r1}, left.1{r2}]
        call _setCursor@i16@i16
        ; const t.24.1{r1}, [string-2]
        lea rcx, [string_2]
        ; call _printString@@u8[t.24.1{r1}]
        call _printString@@u8
        ; move left.1{r2}, left.1{r6}
        mov dx, bx
        ; const arg.7.0{r1}, 4
        mov cx, 4
        ; call _setCursor@i16@i16[arg.7.0{r1}, left.1{r2}]
        call _setCursor@i16@i16
        ; const t.25.1{r1}, [string-3]
        lea rcx, [string_3]
        ; call _printString@@u8[t.25.1{r1}]
        call _printString@@u8
        ; move left.1{r2}, left.1{r6}
        mov dx, bx
        ; const arg.9.0{r1}, 6
        mov cx, 6
        ; call _setCursor@i16@i16[arg.9.0{r1}, left.1{r2}]
        call _setCursor@i16@i16
        ; const t.26.1{r1}, [string-4]
        lea rcx, [string_4]
        ; call _printString@@u8[t.26.1{r1}]
        call _printString@@u8
        ; move left.1{r2}, left.1{r6}
        mov dx, bx
        ; const arg.11.0{r1}, 7
        mov cx, 7
        ; call _setCursor@i16@i16[arg.11.0{r1}, left.1{r2}]
        call _setCursor@i16@i16
        ; const t.27.1{r1}, [string-5]
        lea rcx, [string_5]
        ; call _printString@@u8[t.27.1{r1}]
        call _printString@@u8
        ; const initialDalekCount.1{r0}, 8
        mov al, 8
        ; 297:2 while true
        ; move initialDalekCount.2{r6}, initialDalekCount.1{r0}
        mov bl, al
        jmp while_58
for_59_body:
        ; addrof memVarAddr{r7}, i.2
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], i.2{r0}
        mov [r12], al
        ; call pos.1{r0} = _spawnDalek[] -> i16
        call _spawnDalek
        ; move pos.1{r2}, pos.1{r0}
        mov dx, ax
        ; const arg.14.0{r1}, 65
        mov cl, 65
        ; call _drawObject@u8@i16[arg.14.0{r1}, pos.1{r2}]
        call _drawObject@u8@i16
        ; load i.2{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; sub i.3{r0}, 1
        sub al, 1
for_59:
        ; branch i.2{r0} lteq 0: while_60, for_59_body
        cmp al, 0
        jbe while_60
        ; addrof memVarAddr{r7}, i.2
        lea r12, [rsp+48]
        ; store [memVarAddr{r7}], i.2{r0}
        mov [r12], al
        jmp for_59_body
if_61_end:
        ; 316:4 if !_moveDaleks([])
        ; call t.35.1{r0} = _moveDaleks[] -> bool
        call _moveDaleks
        ; branch t.35.1{r0} equals 0: while_60_break, while_60
        cmp al, 0
        je while_60_break
while_60:
        ; call _printDaleksLeft[]
        call _printDaleksLeft
        ; 312:4 if !_movePlayer([])
        ; call t.34.1{r0} = _movePlayer[] -> bool
        call _movePlayer
        ; branch t.34.1{r0} notequals 0: if_61_end, while_60_break
        cmp al, 0
        jne if_61_end
while_60_break:
        ; call _printDaleksLeft[]
        call _printDaleksLeft
        ; 323:3 if daleksAlive > 0
        ; addrof a.36.1{r0}, daleksAlive
        lea rax, [var_5]
        ; load t.37.1{r0}, [a.36.1{r0}]
        mov al, [rax]
        ; branch t.37.1{r0} gt 0: if_63_then
        cmp al, 0
        ja if_63_then
        ; const top.1{r0}, 7
        mov al, 7
        ; const left.2{r2}, 7
        mov dl, 7
        ; move left.2{r1}, left.2{r2}
        mov cl, dl
        ; addrof memVarAddr{r7}, left.2
        lea r12, [rsp+50]
        ; store [memVarAddr{r7}], left.2{r2}
        mov [r12], dl
        ; addrof memVarAddr{r7}, top.1
        lea r12, [rsp+49]
        ; store [memVarAddr{r7}], top.1{r0}
        mov [r12], al
        ; const arg.19.2{r3}, 19
        mov r8b, 19
        ; const arg.19.3{r4}, 4
        mov r9b, 4
        ; call _drawBox@u8@u8@u8@u8[left.2{r1}, top.1{r2}, arg.19.2{r3}, arg.19.3{r4}]
        call _drawBox@u8@u8@u8@u8
        ; load top.1{r2}, [memVarAddr{r7}]
        mov dl, [r12]
        ; move top.2{r0}, top.1{r2}
        mov al, dl
        ; add top.2{r0}, 2
        add al, 2
        ; move left.3{r1}, left.3{r0}
        mov cl, al
        ; cast t.44.1{r2}(i16), top.2{r0}(u8)
        movzx dx, al
        ; addrof memVarAddr{r7}, top.2
        lea r12, [rsp+51]
        ; store [memVarAddr{r7}], top.2{r0}
        mov [r12], al
        ; move t.45.1{r0}, t.45.1{r2}
        mov ax, dx
        ; addrof memVarAddr{r7}, left.3
        lea r12, [rsp+52]
        ; store [memVarAddr{r7}], left.3{r1}
        mov [r12], cl
        ; move t.44.1{r1}, t.44.1{r2}
        mov cx, dx
        ; call _setCursor@i16@i16[t.44.1{r1}, t.45.1{r2}]
        call _setCursor@i16@i16
        ; const t.46.1{r1}, [string-8]
        lea rcx, [string_8]
        ; call _printString@@u8[t.46.1{r1}]
        call _printString@@u8
        ; addrof memVarAddr{r7}, top.2
        lea r12, [rsp+51]
        ; load top.2{r0}, [memVarAddr{r7}]
        mov al, [r12]
        ; add top.3{r0}, 1
        add al, 1
        ; addrof memVarAddr{r7}, left.3
        lea r12, [rsp+52]
        ; load left.3{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; add left.4{r1}, 6
        add cl, 6
        ; cast t.47.1{r0}(i16), top.3{r0}(u8)
        movzx ax, al
        ; cast t.48.1{r2}(i16), left.4{r1}(u8)
        movzx dx, cl
        ; move t.47.1{r1}, t.47.1{r0}
        mov cx, ax
        ; call _setCursor@i16@i16[t.47.1{r1}, t.48.1{r2}]
        call _setCursor@i16@i16
        ; const t.49.1{r1}, [string-7]
        lea rcx, [string_7]
        ; call _printString@@u8[t.49.1{r1}]
        call _printString@@u8
        ; call key.1{r0} = _getChar[] -> i16
        call _getChar
        ; 355:4 if key == 27
        ; branch key.1{r0} equals 27: while_58_break, if_65_end
        cmp ax, 27
        je while_58_break
        jmp if_65_end
if_63_then:
        ; const top.4{r6}, 7
        mov bl, 7
        ; const left.5{r0}, 9
        mov al, 9
        ; move left.5{r1}, left.5{r0}
        mov cl, al
        ; addrof memVarAddr{r7}, left.5
        lea r12, [rsp+53]
        ; store [memVarAddr{r7}], left.5{r0}
        mov [r12], al
        ; move top.4{r2}, top.4{r6}
        mov dl, bl
        ; const arg.25.2{r3}, 16
        mov r8b, 16
        ; const arg.25.3{r4}, 4
        mov r9b, 4
        ; call _drawBox@u8@u8@u8@u8[left.5{r1}, top.4{r2}, arg.25.2{r3}, arg.25.3{r4}]
        call _drawBox@u8@u8@u8@u8
        ; add top.5{r6}, 2
        add bl, 2
        ; load left.5{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; move left.6{r0}, left.5{r1}
        mov al, cl
        ; add left.6{r0}, 2
        add al, 2
        ; cast t.38.1{r1}(i16), top.5{r6}(u8)
        movzx cx, bl
        ; cast t.39.1{r2}(i16), left.6{r0}(u8)
        movzx dx, al
        ; addrof memVarAddr{r7}, left.6
        lea r12, [rsp+54]
        ; store [memVarAddr{r7}], left.6{r0}
        mov [r12], al
        ; call _setCursor@i16@i16[t.38.1{r1}, t.39.1{r2}]
        call _setCursor@i16@i16
        ; const t.40.1{r1}, [string-6]
        lea rcx, [string_6]
        ; call _printString@@u8[t.40.1{r1}]
        call _printString@@u8
        ; move top.6{r0}, top.5{r6}
        mov al, bl
        ; add top.6{r0}, 1
        add al, 1
        ; load left.6{r1}, [memVarAddr{r7}]
        mov cl, [r12]
        ; add left.7{r1}, 3
        add cl, 3
        ; cast t.41.1{r0}(i16), top.6{r0}(u8)
        movzx ax, al
        ; cast t.42.1{r2}(i16), left.7{r1}(u8)
        movzx dx, cl
        ; move t.41.1{r1}, t.41.1{r0}
        mov cx, ax
        ; call _setCursor@i16@i16[t.41.1{r1}, t.42.1{r2}]
        call _setCursor@i16@i16
        ; const t.43.1{r1}, [string-7]
        lea rcx, [string_7]
        ; call _printString@@u8[t.43.1{r1}]
        call _printString@@u8
        ; call key.2{r0} = _getChar[] -> i16
        call _getChar
        ; 336:4 if key == 27
        ; branch key.2{r0} equals 27: while_58_break, if_64_end
        cmp ax, 27
        je while_58_break
        jmp if_64_end
if_65_end:
        ; move initialDalekCount.6{r0}, initialDalekCount.2{r6}
        mov al, bl
        ; add initialDalekCount.6{r0}, 4
        add al, 4
        ; 360:4 if initialDalekCount > 40
        ; branch initialDalekCount.6{r0} lteq 40: _main.no_critical_edge_18, if_66_then
        cmp al, 40
        jbe _main.no_critical_edge_18
        jmp if_66_then
if_64_end:
        ; const initialDalekCount.7{r0}, 8
        mov al, 8
        ; move initialDalekCount.2{r6}, initialDalekCount.7{r0}
        mov bl, al
        jmp while_58
_main.no_critical_edge_18:
        ; move initialDalekCount.2{r6}, initialDalekCount.6{r0}
        mov bl, al
        jmp while_58
if_66_then:
        ; const initialDalekCount.8{r0}, 40
        mov al, 40
        ; move initialDalekCount.2{r6}, initialDalekCount.8{r0}
        mov bl, al
while_58:
        ; call _drawOutline[]
        call _drawOutline
        ; call t.28.1{r0} = _randomPos[] -> i16
        call _randomPos
        ; addrof a.29.1{r1}, playerPos
        lea rcx, [var_6]
        ; store [a.29.1{r1}], t.28.1{r0}
        mov [rcx], ax
        ; const t.30.1{r0}, 0
        mov al, 0
        ; addrof a.31.1{r1}, dalekCount
        lea rcx, [var_4]
        ; store [a.31.1{r1}], t.30.1{r0}
        mov [rcx], al
        ; addrof a.33.1{r1}, daleksAlive
        lea rcx, [var_5]
        ; store [a.33.1{r1}], t.32.1{r0}
        mov [rcx], al
        ; move i.1{r0}, initialDalekCount.2{r6}
        mov al, bl
        ; 304:3 for i > 0
        jmp for_59
while_58_break:
        ; const arg.33.0{r1}, 18
        mov cx, 18
        ; const arg.33.1{r2}, 0
        mov dx, 0
        ; call _setCursor@i16@i16[arg.33.0{r1}, arg.33.1{r2}]
        call _setCursor@i16@i16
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
        ; variable 3: positions[] (i16*/80)
        var_3 rb 80
        ; variable 4: dalekCount (u8/1)
        var_4 rb 1
        ; variable 5: daleksAlive (u8/1)
        var_5 rb 1
        ; variable 6: playerPos (i16/2)
        var_6 rb 2

section '.data' data readable
        string_0 db 'Dalek', 0x00
        string_1 db 'QWE', 0x00
        string_2 db 'A D', 0x00
        string_3 db 'ZXC', 0x00
        string_4 db 'Stay', 0x00
        string_5 db 'Telep', 0x00
        string_6 db 'You', 0x27, 've died :(', 0x00
        string_7 db 'ESC -> exit', 0x00
        string_8 db 'Level finished :)', 0x00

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
