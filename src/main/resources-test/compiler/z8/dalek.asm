        .const  RP    = %FD
        .const  SPH   = %FE
        .const  SPL   = %FF

        .org %e000

        srp  #%20
        jr   main

        ; void printUint_Pu8
        ; arg number (u8): r0
printUint_Pu8:
        ; cast t.1.1{r0}(i32), param.number{r0}(u8)
        ld   r3, r0
        ld   r2, #0
        ld   r1, #0
        ld   r0, #0
        ; call printUint_Pi32[t.1.1{r0}]
        call printUint_Pi32
        ret

        ; bool isDalekOrWreckageAt_Pi16
        ; arg pos (i16): r0
isDalekOrWreckageAt_Pi16:
        ; save clobbered non-volatile registers
        push r8
        push r9
        ; const i.1{r2}, 0
        ld   r2, #%00
        ; 35:2 for i < dalekCount
        jr   for_1

for_1_body:
        ; 36:3 if [...] & 32767 == pos
        ; cast t.7.1{r3}(i16), i.2{r2}(u8)
        ld   r4, r2
        ld   r3, #0
        ; const t.8.1{r5}, 2
        ld   r5, #%00
        ld   r6, #%02
        ; mul t.8.2{r5}, t.7.1{r3}
        ld   %12, r5
        ld   %13, r6
        ld   %14, r3
        ld   %15, r4
        srp  #%10
        call %00BA ; mul
        srp  #%20
        ld   r5, %12
        ld   r6, %13
        ; addrof t.6.1{r8}, positions
        ld   r8, #hi(var_0)
        ld   r9, #lo(var_0)
        ; add t.6.2{r8}, t.8.2{r5}
        add  r9, r6
        adc  r8, r5
        ; load t.5.1{r3}, [t.6.2{r8}]
        lde  r3, @rr8
        incw r8
        lde  r4, @rr8
        decw r8
        ; and t.4.1{r3}, 32767
        and  r3, #%7f
        ; branch t.4.1{r3} equals param.pos{r0}: if_2_then
        cp   r4, r1
        jr   ne, .notEquals1
        cp   r3, r0
        jr   eq, if_2_then
.notEquals1:
        ; add i.3{r2}, 1
        inc  r2
for_1:
        ; addrof a.2.1{r4}, dalekCount
        ld   r4, #hi(var_1)
        ld   r5, #lo(var_1)
        ; load t.3.1{r3}, [a.2.1{r4}]
        lde  r3, @rr4
        ; branch i.2{r2} lt t.3.1{r3}: for_1_body
        cp   r2, r3
        jr   ult, for_1_body
        ; const {r0}, 0
        ld   r0, #%00
        jr   isDalekOrWreckageAt_Pi16_ret

if_2_then:
        ; const {r0}, 1
        ld   r0, #%01
isDalekOrWreckageAt_Pi16_ret:
        ; restore clobbered non-volatile registers
        pop  r9
        pop  r8
        ret

        ; u8 posToX_Pi16
        ; arg pos (i16): r0
posToX_Pi16:
        ; 44:25 return (u8)
        ; and t.2.1{r0}, 255
        clr  r0
        ; cast t.1.1{r0}(u8), t.2.1{r0}(i16)
        ld   r0, r1
        ret

        ; u8 posToY_Pi16
        ; arg pos (i16): r0
posToY_Pi16:
        ; 48:43 return (u8)
        ; shiftright t.3.1{r0}, 8
        ld   r1, r0
        rl   r0
        sbc  r0, r0
        ; and t.2.1{r0}, 127
        and  r1, #%7f
        clr  r0
        ; cast t.1.1{r0}(u8), t.2.1{r0}(i16)
        ld   r0, r1
        ret

        ; void setCursor_Pi16
        ; arg pos (i16): r0
setCursor_Pi16:
        ; save clobbered non-volatile registers
        push r8
        push r9
        push r10
        push r11
        ; move param.pos{r8}, pos{r0}
        ld   r9, r1
        ld   r8, r0
        ; call t.3.1{r0} = posToY_Pi16[param.pos{r0}] -> u8
        call posToY_Pi16
        ; cast t.2.1{r0}(i16), t.3.1{r0}(u8)
        ld   r1, r0
        ld   r0, #0
        ; move t.1.1{r10}, t.2.1{r0}
        ld   r11, r1
        ld   r10, r0
        ; add t.1.1{r10}, 2
        add  r11, #%02
        adc  r10, #%00
        ; move param.pos{r0}, param.pos{r8}
        ld   r0, r8
        ld   r1, r9
        ; call t.6.1{r0} = posToX_Pi16[param.pos{r0}] -> u8
        call posToX_Pi16
        ; cast t.5.1{r0}(i16), t.6.1{r0}(u8)
        ld   r1, r0
        ld   r0, #0
        ; move t.4.1{r2}, t.5.1{r0}
        ld   r3, r1
        ld   r2, r0
        ; add t.4.1{r2}, 1
        incw r2
        ; move t.1.1{r0}, t.1.1{r10}
        ld   r0, r10
        ld   r1, r11
        ; call setCursor_Pi16_Pi16[t.1.1{r0}, t.4.1{r2}]
        call setCursor_Pi16_Pi16
        ; restore clobbered non-volatile registers
        pop  r11
        pop  r10
        pop  r9
        pop  r8
        ret

        ; void drawObject_Pu8_Pi16
        ; arg chr (u8): r0
        ; arg pos (i16): r1
drawObject_Pu8_Pi16:
        ; save clobbered non-volatile registers
        push r8
        ; move param.chr{r8}, chr{r0}
        ld   r8, r0
        ; move param.pos{r0}, param.pos{r1}
        ld   r0, r1
        ld   r1, r2
        ; call setCursor_Pi16[param.pos{r0}]
        call setCursor_Pi16
        ; move param.chr{r0}, param.chr{r8}
        ld   r0, r8
        ; call printChar_Pu8[param.chr{r0}]
        call printChar_Pu8
        ; restore clobbered non-volatile registers
        pop  r8
        ret

        ; void drawBoxLine_Pu8_Pu8_Pu8_Pu8
        ; arg firstChar (u8): r0
        ; arg count (u8): r1
        ; arg interior (u8): r2
        ; arg lastChar (u8): r3
drawBoxLine_Pu8_Pu8_Pu8_Pu8:
        ; save clobbered non-volatile registers
        push r8
        push r9
        push r10
        ; move param.count{r8}, count{r1}
        ld   r8, r1
        ; move param.interior{r9}, interior{r2}
        ld   r9, r2
        ; move param.lastChar{r10}, lastChar{r3}
        ld   r10, r3
        ; call printChar_Pu8[param.firstChar{r0}]
        call printChar_Pu8
        ; move i.1{r0}, param.count{r8}
        ld   r0, r8
        ; 63:2 for i > 0
        jr   for_3

for_3_body:
        ; move param.interior{r0}, param.interior{r9}
        ld   r0, r9
        ; call printChar_Pu8[param.interior{r0}]
        call printChar_Pu8
        ; move i.3{r0}, i.2{r8}
        ld   r0, r8
        ; sub i.3{r0}, 1
        dec  r0
        ; move i.2{r8}, i.3{r0}
        ld   r8, r0
for_3:
        ; branch i.2{r8} gt 0: for_3_body
        cp   r8, #%00
        jr   ugt, for_3_body
        ; move param.lastChar{r0}, param.lastChar{r10}
        ld   r0, r10
        ; call printChar_Pu8[param.lastChar{r0}]
        call printChar_Pu8
        ; restore clobbered non-volatile registers
        pop  r10
        pop  r9
        pop  r8
        ret

        ; void drawBox_Pu8_Pu8_Pu8_Pu8
        ; arg left (u8): r0
        ; arg top (u8): r1
        ; arg width (u8): r2
        ; arg height (u8): r3
drawBox_Pu8_Pu8_Pu8_Pu8:
        ; save clobbered non-volatile registers
        push r8
        push r9
        push r10
        push r11
        ; move param.left{r8}, left{r0}
        ld   r8, r0
        ; move param.top{r9}, top{r1}
        ld   r9, r1
        ; move param.width{r10}, width{r2}
        ld   r10, r2
        ; move param.height{r11}, height{r3}
        ld   r11, r3
        ; cast t.5.1{r0}(i16), param.top{r9}(u8)
        ld   r1, r9
        ld   r0, #0
        ; cast t.6.1{r2}(i16), param.left{r8}(u8)
        ld   r3, r8
        ld   r2, #0
        ; call setCursor_Pi16_Pi16[t.5.1{r0}, t.6.1{r2}]
        call setCursor_Pi16_Pi16
        ; move param.width{r1}, param.width{r10}
        ld   r1, r10
        ; const arg.1.0{r0}, 43
        ld   r0, #%2b
        ; const arg.1.2{r2}, 45
        ld   r2, #%2d
        ; const arg.1.3{r3}, 43
        ld   r3, #%2b
        ; call drawBoxLine_Pu8_Pu8_Pu8_Pu8[arg.1.0{r0}, param.width{r1}, arg.1.2{r2}, arg.1.3{r3}]
        call drawBoxLine_Pu8_Pu8_Pu8_Pu8
        ; move top.1{r0}, param.top{r9}
        ld   r0, r9
        ; add top.1{r0}, 1
        inc  r0
        ; move h.1{r1}, param.height{r11}
        ld   r1, r11
        ; 73:2 for h > 0
        ; move top.2{r9}, top.1{r0}
        ld   r9, r0
        jr   for_4

for_4_body:
        ; cast t.7.1{r0}(i16), top.2{r9}(u8)
        ld   r1, r9
        ld   r0, #0
        ; cast t.8.1{r2}(i16), param.left{r8}(u8)
        ld   r3, r8
        ld   r2, #0
        ; call setCursor_Pi16_Pi16[t.7.1{r0}, t.8.1{r2}]
        call setCursor_Pi16_Pi16
        ; move param.width{r1}, param.width{r10}
        ld   r1, r10
        ; const arg.3.0{r0}, 124
        ld   r0, #%7c
        ; const arg.3.2{r2}, 32
        ld   r2, #%20
        ; const arg.3.3{r3}, 124
        ld   r3, #%7c
        ; call drawBoxLine_Pu8_Pu8_Pu8_Pu8[arg.3.0{r0}, param.width{r1}, arg.3.2{r2}, arg.3.3{r3}]
        call drawBoxLine_Pu8_Pu8_Pu8_Pu8
        ; move top.3{r0}, top.2{r9}
        ld   r0, r9
        ; add top.3{r0}, 1
        inc  r0
        ; move h.3{r1}, h.2{r11}
        ld   r1, r11
        ; sub h.3{r1}, 1
        dec  r1
        ; move top.2{r9}, top.3{r0}
        ld   r9, r0
        ; move h.2{r11}, h.3{r1}
        ld   r11, r1
for_4:
        ; branch h.2{r11} gt 0: for_4_body
        cp   r11, #%00
        jr   ugt, for_4_body
        ; cast t.9.1{r0}(i16), top.2{r9}(u8)
        ld   r1, r9
        ld   r0, #0
        ; cast t.10.1{r2}(i16), param.left{r8}(u8)
        ld   r3, r8
        ld   r2, #0
        ; call setCursor_Pi16_Pi16[t.9.1{r0}, t.10.1{r2}]
        call setCursor_Pi16_Pi16
        ; move param.width{r1}, param.width{r10}
        ld   r1, r10
        ; const arg.5.0{r0}, 43
        ld   r0, #%2b
        ; const arg.5.2{r2}, 45
        ld   r2, #%2d
        ; const arg.5.3{r3}, 43
        ld   r3, #%2b
        ; call drawBoxLine_Pu8_Pu8_Pu8_Pu8[arg.5.0{r0}, param.width{r1}, arg.5.2{r2}, arg.5.3{r3}]
        call drawBoxLine_Pu8_Pu8_Pu8_Pu8
        ; restore clobbered non-volatile registers
        pop  r11
        pop  r10
        pop  r9
        pop  r8
        ret

        ; void drawOutline
drawOutline:
        ; const arg.0.0{r0}, 0
        ld   r0, #%00
        ; const arg.0.1{r1}, 1
        ld   r1, #%01
        ; const arg.0.2{r2}, 32
        ld   r2, #%20
        ; const arg.0.3{r3}, 16
        ld   r3, #%10
        ; call drawBox_Pu8_Pu8_Pu8_Pu8[arg.0.0{r0}, arg.0.1{r1}, arg.0.2{r2}, arg.0.3{r3}]
        call drawBox_Pu8_Pu8_Pu8_Pu8
        ret

        ; i16 randomPos
randomPos:
        ; call t.1.1{r0} = random16[] -> i16
        call random16
        ; and rnd.1{r0}, 511
        and  r0, #%01
        ; 88:34 return rnd >> 5 << 8 | rnd & 31
        ; move t.4.1{r2}, rnd.1{r0}
        ld   r3, r1
        ld   r2, r0
        ; shiftright t.4.1{r2}, 5
        sra  r2
        rrc  r3
        sra  r2
        rrc  r3
        sra  r2
        rrc  r3
        sra  r2
        rrc  r3
        sra  r2
        rrc  r3
        ; shiftleft t.3.1{r2}, 8
        ld   r2, r3
        clr  r3
        ; and t.5.1{r0}, 31
        and  r1, #%1f
        clr  r0
        ; or t.2.1{r2}, t.5.1{r0}
        or   r2, r0
        or   r3, r1
        ; move t.2.1{r0}, t.2.1{r2}
        ld   r0, r2
        ld   r1, r3
        ret

        ; u8 distance_Pu8_Pu8
        ; arg a (u8): r0
        ; arg b (u8): r1
distance_Pu8_Pu8:
        ; move param.a{r2}, a{r0}
        ld   r2, r0
        ; branch param.a{r2} gt param.b{r1}: if_5_then
        cp   r2, r1
        jr   ugt, if_5_then
        ; 95:11 return a - b
        ; sub t.3.1{r0}, param.b{r1}
        sub  r0, r1
        jr   distance_Pu8_Pu8_ret

if_5_then:
        ; 93:12 return b - a
        ; sub t.2.1{r1}, param.a{r2}
        sub  r1, r2
        ; move t.2.1{r0}, t.2.1{r1}
        ld   r0, r1
distance_Pu8_Pu8_ret:
        ret

        ; i16 spawnDalek
spawnDalek:
        ; save clobbered non-volatile registers
        push r8
        push r9
        push r10
        push r11
        push r12
        push r13
        ; addrof a.5.1{r0}, playerPos
        ld   r0, #hi(var_3)
        ld   r1, #lo(var_3)
        ; load t.6.1{r2}, [a.5.1{r0}]
        lde  r2, @rr0
        incw r0
        lde  r3, @rr0
        decw r0
        ; move t.6.1{r0}, t.6.1{r2}
        ld   r0, r2
        ld   r1, r3
        ; call playerX.1{r0} = posToX_Pi16[t.6.1{r0}] -> u8
        call posToX_Pi16
        ; move playerX.1{r8}, playerX.1{r0}
        ld   r8, r0
        ; addrof a.7.1{r0}, playerPos
        ld   r0, #hi(var_3)
        ld   r1, #lo(var_3)
        ; load t.8.1{r2}, [a.7.1{r0}]
        lde  r2, @rr0
        incw r0
        lde  r3, @rr0
        decw r0
        ; move t.8.1{r0}, t.8.1{r2}
        ld   r0, r2
        ld   r1, r3
        ; call playerY.1{r0} = posToY_Pi16[t.8.1{r0}] -> u8
        call posToY_Pi16
        ; move playerY.1{r9}, playerY.1{r0}
        ld   r9, r0
        ; 101:2 while true
        jr   while_6

if_7_end:
        ; move pos.1{r0}, pos.1{r10}
        ld   r0, r10
        ld   r1, r11
        ; call x.1{r0} = posToX_Pi16[pos.1{r0}] -> u8
        call posToX_Pi16
        ; move x.1{r12}, x.1{r0}
        ld   r12, r0
        ; move pos.1{r0}, pos.1{r10}
        ld   r0, r10
        ld   r1, r11
        ; call y.1{r0} = posToY_Pi16[pos.1{r0}] -> u8
        call posToY_Pi16
        ; move y.1{r13}, y.1{r0}
        ld   r13, r0
        ; 109:3 if distance_Pu8_Pu8([ExprVarAccess[varName=playerX, index=0, scope=function, type=u8, varIsArray=false, location=109:15], ExprVarAccess[varName=x, index=3, scope=function, type=u8, varIsArray=false, location=109:24]]) < 2 && distance_Pu8_Pu8([ExprVarAccess[varName=playerY, index=1, scope=function, type=u8, varIsArray=false, location=110:15], ExprVarAccess[varName=y, index=4, scope=function, type=u8, varIsArray=false, location=110:24]]) < 2
        ; move playerX.1{r0}, playerX.1{r8}
        ld   r0, r8
        ; move x.1{r1}, x.1{r12}
        ld   r1, r12
        ; call t.10.1{r0} = distance_Pu8_Pu8[playerX.1{r0}, x.1{r1}] -> u8
        call distance_Pu8_Pu8
        ; branch t.10.1{r0} gteq 2: if_8_end
        cp   r0, #%02
        jr   uge, if_8_end
        ; move playerY.1{r0}, playerY.1{r9}
        ld   r0, r9
        ; move y.1{r1}, y.1{r13}
        ld   r1, r13
        ; call t.11.1{r0} = distance_Pu8_Pu8[playerY.1{r0}, y.1{r1}] -> u8
        call distance_Pu8_Pu8
        ; branch t.11.1{r0} gteq 2: if_8_end, while_6
        cp   r0, #%02
        jr   uge, if_8_end
while_6:
        ; call pos.1{r0} = randomPos[] -> i16
        call randomPos
        ; move pos.1{r10}, pos.1{r0}
        ld   r11, r1
        ld   r10, r0
        ; 103:3 if isDalekOrWreckageAt_Pi16([ExprVarAccess[varName=pos, index=2, scope=function, type=i16, varIsArray=false, location=103:26]])
        ; call t.9.1{r0} = isDalekOrWreckageAt_Pi16[pos.1{r0}] -> bool
        call isDalekOrWreckageAt_Pi16
        ; branch t.9.1{r0} notequals 0: while_6, if_7_end
        cp   r0, #%00
        jr   ne, while_6
        jr   if_7_end

if_8_end:
        ; addrof a.14.1{r0}, dalekCount
        ld   r0, #hi(var_1)
        ld   r1, #lo(var_1)
        ; load t.15.1{r2}, [a.14.1{r0}]
        lde  r2, @rr0
        ; cast t.13.1{r0}(i16), t.15.1{r2}(u8)
        ld   r1, r2
        ld   r0, #0
        ; const t.16.1{r2}, 2
        ld   r2, #%00
        ld   r3, #%02
        ; mul t.16.2{r2}, t.13.1{r0}
        ld   %12, r2
        ld   %13, r3
        ld   %14, r0
        ld   %15, r1
        srp  #%10
        call %00BA ; mul
        srp  #%20
        ld   r2, %12
        ld   r3, %13
        ; addrof t.12.1{r0}, positions
        ld   r0, #hi(var_0)
        ld   r1, #lo(var_0)
        ; add t.12.2{r0}, t.16.2{r2}
        add  r1, r3
        adc  r0, r2
        ; move pos.1{r2}, pos.1{r10}
        ld   r2, r10
        ld   r3, r11
        ; store [t.12.2{r0}], pos.1{r2}
        lde  @rr0, r2
        incw r0
        lde  @rr0, r3
        decw r0
        ; addrof a.18.1{r0}, dalekCount
        ld   r0, #hi(var_1)
        ld   r1, #lo(var_1)
        ; load t.19.1{r4}, [a.18.1{r0}]
        lde  r4, @rr0
        ; move t.17.1{r0}, t.19.1{r4}
        ld   r0, r4
        ; add t.17.1{r0}, 1
        inc  r0
        ; addrof a.20.1{r4}, dalekCount
        ld   r4, #hi(var_1)
        ld   r5, #lo(var_1)
        ; store [a.20.1{r4}], t.17.1{r0}
        lde  @rr4, r0
        ; addrof a.22.1{r0}, daleksAlive
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.23.1{r4}, [a.22.1{r0}]
        lde  r4, @rr0
        ; move t.21.1{r0}, t.23.1{r4}
        ld   r0, r4
        ; add t.21.1{r0}, 1
        inc  r0
        ; addrof a.24.1{r4}, daleksAlive
        ld   r4, #hi(var_2)
        ld   r5, #lo(var_2)
        ; store [a.24.1{r4}], t.21.1{r0}
        lde  @rr4, r0
        ; 116:10 return pos
        ; move pos.1{r0}, pos.1{r2}
        ld   r0, r2
        ld   r1, r3
        ; restore clobbered non-volatile registers
        pop  r13
        pop  r12
        pop  r11
        pop  r10
        pop  r9
        pop  r8
        ret

        ; bool movePlayer
movePlayer:
        ; save clobbered non-volatile registers
        push r8
        push r9
        push r10
        push r11
        push r12
        ; addrof a.4.1{r0}, playerPos
        ld   r0, #hi(var_3)
        ld   r1, #lo(var_3)
        ; load t.5.1{r2}, [a.4.1{r0}]
        lde  r2, @rr0
        incw r0
        lde  r3, @rr0
        decw r0
        ; move t.5.1{r1}, t.5.1{r2}
        ld   r1, r2
        ld   r2, r3
        ; const arg.0.0{r0}, 64
        ld   r0, #%40
        ; call drawObject_Pu8_Pi16[arg.0.0{r0}, t.5.1{r1}]
        call drawObject_Pu8_Pi16
        ; addrof a.6.1{r0}, playerPos
        ld   r0, #hi(var_3)
        ld   r1, #lo(var_3)
        ; load t.7.1{r2}, [a.6.1{r0}]
        lde  r2, @rr0
        incw r0
        lde  r3, @rr0
        decw r0
        ; move t.7.1{r0}, t.7.1{r2}
        ld   r0, r2
        ld   r1, r3
        ; call setCursor_Pi16[t.7.1{r0}]
        call setCursor_Pi16
        ; 125:2 while true
        jr   while_10

if_11_end:
        ; branch key.1{r8} gteq 97: and_13
        cp   r8, #%00
        jr   gt, and_13
        jr   ne, .gt2
        cp   r9, #%61
        jr   uge, and_13
.gt2:
        ; move key.2{r0}, key.1{r8}
        ld   r0, r8
        ld   r1, r9
        jr   if_12_end

and_13:
        ; branch key.1{r8} lteq 122: if_12_then
        cp   r8, #%00
        jr   lt, if_12_then
        jr   ne, .lt3
        cp   r9, #%7a
        jr   ule, if_12_then
.lt3:
        ; move key.2{r0}, key.1{r8}
        ld   r0, r8
        ld   r1, r9
        jr   if_12_end

if_12_then:
        ; move key.3{r0}, key.1{r8}
        ld   r0, r8
        ld   r1, r9
        ; sub key.3{r0}, 32
        sub  r1, #%20
        sbc  r0, #%00
if_12_end:
        ; branch key.2{r0} equals 89: if_14_then
        cp   r1, #%59
        jr   ne, .notEquals4
        cp   r0, #%00
        jr   eq, if_14_then
.notEquals4:
        ; move key.4{r8}, key.2{r0}
        ld   r9, r1
        ld   r8, r0
        jr   if_14_end

if_14_then:
        ; const key.5{r0}, 90
        ld   r0, #%00
        ld   r1, #%5a
        ; move key.4{r8}, key.5{r0}
        ld   r9, r1
        ld   r8, r0
if_14_end:
        ; branch key.4{r8} equals 83: if_15_then
        cp   r9, #%53
        jr   ne, .notEquals5
        cp   r8, #%00
        jr   eq, if_15_then
.notEquals5:
        ; addrof a.8.1{r0}, playerPos
        ld   r0, #hi(var_3)
        ld   r1, #lo(var_3)
        ; load pos.1{r10}, [a.8.1{r0}]
        lde  r10, @rr0
        incw r0
        lde  r11, @rr0
        decw r0
        ; move pos.1{r0}, pos.1{r10}
        ld   r0, r10
        ld   r1, r11
        ; call x.1{r0} = posToX_Pi16[pos.1{r0}] -> u8
        call posToX_Pi16
        ; move x.1{r12}, x.1{r0}
        ld   r12, r0
        ; move pos.1{r0}, pos.1{r10}
        ld   r0, r10
        ld   r1, r11
        ; call y.1{r0} = posToY_Pi16[pos.1{r0}] -> u8
        call posToY_Pi16
        ; 145:3 if x > 0 && key == 81 || key == 65 || key == 90
        ; branch x.1{r12} gt 0: and_17
        cp   r12, #%00
        jr   ugt, and_17
        ; move pos.2{r1}, pos.1{r10}
        ld   r1, r10
        ld   r2, r11
        jr   if_16_end

and_17:
        ; branch key.4{r8} equals 81: if_16_then
        cp   r9, #%51
        jr   ne, .notEquals6
        cp   r8, #%00
        jr   eq, if_16_then
.notEquals6:
        ; branch key.4{r8} equals 65: if_16_then
        cp   r9, #%41
        jr   ne, .notEquals7
        cp   r8, #%00
        jr   eq, if_16_then
.notEquals7:
        ; branch key.4{r8} equals 90: if_16_then
        cp   r9, #%5a
        jr   ne, .notEquals8
        cp   r8, #%00
        jr   eq, if_16_then
.notEquals8:
        ; move pos.2{r1}, pos.1{r10}
        ld   r1, r10
        ld   r2, r11
        jr   if_16_end

if_16_then:
        ; move pos.5{r1}, pos.1{r10}
        ld   r1, r10
        ld   r2, r11
        ; sub pos.5{r1}, 1
        sub  r2, #%01
        sbc  r1, #%00
if_16_end:
        ; branch x.1{r12} gteq 31: if_20_end
        cp   r12, #%1f
        jr   uge, if_20_end
        ; branch key.4{r8} equals 69: if_20_then
        cp   r9, #%45
        jr   ne, .notEquals9
        cp   r8, #%00
        jr   eq, if_20_then
.notEquals9:
        ; branch key.4{r8} equals 68: if_20_then
        cp   r9, #%44
        jr   ne, .notEquals10
        cp   r8, #%00
        jr   eq, if_20_then
.notEquals10:
        ; branch key.4{r8} notequals 67: if_20_end, if_20_then
        cp   r9, #%43
        jr   ne, if_20_end
        cp   r8, #%00
        jr   ne, if_20_end
if_20_then:
        ; add pos.8{r1}, 1
        add  r2, #%01
        adc  r1, #%00
if_20_end:
        ; branch y.1{r0} lteq 0: if_24_end
        cp   r0, #%00
        jr   ule, if_24_end
        ; branch key.4{r8} equals 81: if_24_then
        cp   r9, #%51
        jr   ne, .notEquals11
        cp   r8, #%00
        jr   eq, if_24_then
.notEquals11:
        ; branch key.4{r8} equals 87: if_24_then
        cp   r9, #%57
        jr   ne, .notEquals12
        cp   r8, #%00
        jr   eq, if_24_then
.notEquals12:
        ; branch key.4{r8} notequals 69: if_24_end, if_24_then
        cp   r9, #%45
        jr   ne, if_24_end
        cp   r8, #%00
        jr   ne, if_24_end
if_24_then:
        ; sub pos.11{r1}, 256
        sub  r2, #%00
        sbc  r1, #%01
if_24_end:
        ; branch y.1{r0} lt 15: and_29
        cp   r0, #%0f
        jr   ult, and_29
        ; move pos.10{r0}, pos.7{r1}
        ld   r0, r1
        ld   r1, r2
        jr   if_28_end

and_29:
        ; branch key.4{r8} equals 90: if_28_then
        cp   r9, #%5a
        jr   ne, .notEquals13
        cp   r8, #%00
        jr   eq, if_28_then
.notEquals13:
        ; branch key.4{r8} equals 88: if_28_then
        cp   r9, #%58
        jr   ne, .notEquals14
        cp   r8, #%00
        jr   eq, if_28_then
.notEquals14:
        ; branch key.4{r8} equals 67: if_28_then
        cp   r9, #%43
        jr   ne, .notEquals15
        cp   r8, #%00
        jr   eq, if_28_then
.notEquals15:
        ; move pos.10{r0}, pos.7{r1}
        ld   r0, r1
        ld   r1, r2
        jr   if_28_end

if_28_then:
        ; move pos.14{r0}, pos.7{r1}
        ld   r0, r1
        ld   r1, r2
        ; add pos.14{r0}, 256
        add  r1, #%00
        adc  r0, #%01
if_28_end:
        ; branch key.4{r8} equals 84: while_33
        cp   r9, #%54
        jr   ne, .notEquals16
        cp   r8, #%00
        jr   eq, while_33
.notEquals16:
        ; move pos.13{r8}, pos.10{r0}
        ld   r9, r1
        ld   r8, r0
        jr   if_32_end

if_34_end:
        ; 164:5 if isDalekOrWreckageAt_Pi16([ExprVarAccess[varName=pos, index=1, scope=function, type=i16, varIsArray=false, location=164:28]])
        ; move pos.15{r0}, pos.15{r8}
        ld   r0, r8
        ld   r1, r9
        ; call t.11.1{r0} = isDalekOrWreckageAt_Pi16[pos.15{r0}] -> bool
        call isDalekOrWreckageAt_Pi16
        ; branch t.11.1{r0} equals 0: if_32_end, while_33
        cp   r0, #%00
        jr   eq, if_32_end
while_33:
        ; call pos.15{r0} = randomPos[] -> i16
        call randomPos
        ; move pos.15{r8}, pos.15{r0}
        ld   r9, r1
        ld   r8, r0
        ; 160:5 if pos == playerPos
        ; addrof a.9.1{r0}, playerPos
        ld   r0, #hi(var_3)
        ld   r1, #lo(var_3)
        ; load t.10.1{r2}, [a.9.1{r0}]
        lde  r2, @rr0
        incw r0
        lde  r3, @rr0
        decw r0
        ; branch pos.15{r8} equals t.10.1{r2}: while_33, if_34_end
        cp   r9, r3
        jr   ne, .notEquals17
        cp   r8, r2
        jr   eq, while_33
.notEquals17:
        jr   if_34_end

if_32_end:
        ; 172:3 if pos == playerPos
        ; addrof a.12.1{r0}, playerPos
        ld   r0, #hi(var_3)
        ld   r1, #lo(var_3)
        ; load t.13.1{r2}, [a.12.1{r0}]
        lde  r2, @rr0
        incw r0
        lde  r3, @rr0
        decw r0
        ; branch pos.13{r8} equals t.13.1{r2}: while_10
        cp   r9, r3
        jr   ne, .notEquals18
        cp   r8, r2
        jr   eq, while_10
.notEquals18:
        ; 176:3 if isDalekOrWreckageAt_Pi16([ExprVarAccess[varName=pos, index=1, scope=function, type=i16, varIsArray=false, location=176:26]])
        ; move pos.13{r0}, pos.13{r8}
        ld   r0, r8
        ld   r1, r9
        ; call t.14.1{r0} = isDalekOrWreckageAt_Pi16[pos.13{r0}] -> bool
        call isDalekOrWreckageAt_Pi16
        ; branch t.14.1{r0} equals 0: if_37_end, while_10
        cp   r0, #%00
        jr   eq, if_37_end
while_10:
        ; call key.1{r0} = getChar[] -> i16
        call getChar
        ; move key.1{r8}, key.1{r0}
        ld   r9, r1
        ld   r8, r0
        ; 127:3 if key == 27
        ; branch key.1{r8} notequals 27: if_11_end
        cp   r9, #%1b
        jr   ne, if_11_end
        cp   r8, #%00
        jr   ne, if_11_end
        ; const {r0}, 0
        ld   r0, #%00
        jr   movePlayer_ret

if_15_then:
        ; const {r0}, 1
        ld   r0, #%01
        jr   movePlayer_ret

if_37_end:
        ; addrof a.15.1{r2}, playerPos
        ld   r2, #hi(var_3)
        ld   r3, #lo(var_3)
        ; load t.16.1{r4}, [a.15.1{r2}]
        lde  r4, @rr2
        incw r2
        lde  r5, @rr2
        decw r2
        ; move t.16.1{r1}, t.16.1{r4}
        ld   r1, r4
        ld   r2, r5
        ; const arg.8.0{r0}, 32
        ld   r0, #%20
        ; call drawObject_Pu8_Pi16[arg.8.0{r0}, t.16.1{r1}]
        call drawObject_Pu8_Pi16
        ; move t.17.1{r0}, pos.13{r8}
        ld   r0, r8
        ld   r1, r9
        ; addrof a.18.1{r2}, playerPos
        ld   r2, #hi(var_3)
        ld   r3, #lo(var_3)
        ; store [a.18.1{r2}], t.17.1{r0}
        lde  @rr2, r0
        incw r2
        lde  @rr2, r1
        decw r2
        ; move pos.13{r1}, pos.13{r8}
        ld   r1, r8
        ld   r2, r9
        ; const arg.9.0{r0}, 64
        ld   r0, #%40
        ; call drawObject_Pu8_Pi16[arg.9.0{r0}, pos.13{r1}]
        call drawObject_Pu8_Pi16
        ; const {r0}, 1
        ld   r0, #%01
movePlayer_ret:
        ; restore clobbered non-volatile registers
        pop  r12
        pop  r11
        pop  r10
        pop  r9
        pop  r8
        ret

        ; void detectCollisions
detectCollisions:
        ; save clobbered non-volatile registers
        push r8
        push r9
        push r10
        push r11
        ; const i.1{r0}, 0
        ld   r0, #%00
        ; 190:2 for i < dalekCount
        ; move i.2{r8}, i.1{r0}
        ld   r8, r0
        jr   for_38

for_38_body:
        ; cast t.9.1{r0}(i16), i.2{r8}(u8)
        ld   r1, r8
        ld   r0, #0
        ; const t.10.1{r2}, 2
        ld   r2, #%00
        ld   r3, #%02
        ; mul t.10.2{r2}, t.9.1{r0}
        ld   %12, r2
        ld   %13, r3
        ld   %14, r0
        ld   %15, r1
        srp  #%10
        call %00BA ; mul
        srp  #%20
        ld   r2, %12
        ld   r3, %13
        ; addrof t.8.1{r0}, positions
        ld   r0, #hi(var_0)
        ld   r1, #lo(var_0)
        ; add t.8.2{r0}, t.10.2{r2}
        add  r1, r3
        adc  r0, r2
        ; load pos1.1{r2}, [t.8.2{r0}]
        lde  r2, @rr0
        incw r0
        lde  r3, @rr0
        decw r0
        ; move j.1{r0}, i.2{r8}
        ld   r0, r8
        ; add j.1{r0}, 1
        inc  r0
        ; 192:3 for j < dalekCount
        ; move pos1.2{r9}, pos1.1{r2}
        ld   r10, r3
        ld   r9, r2
        ; move j.2{r11}, j.1{r0}
        ld   r11, r0
        jr   for_39

for_39_body:
        ; cast t.14.1{r0}(i16), j.2{r11}(u8)
        ld   r1, r11
        ld   r0, #0
        ; const t.15.1{r2}, 2
        ld   r2, #%00
        ld   r3, #%02
        ; mul t.15.2{r2}, t.14.1{r0}
        ld   %12, r2
        ld   %13, r3
        ld   %14, r0
        ld   %15, r1
        srp  #%10
        call %00BA ; mul
        srp  #%20
        ld   r2, %12
        ld   r3, %13
        ; addrof t.13.1{r0}, positions
        ld   r0, #hi(var_0)
        ld   r1, #lo(var_0)
        ; add t.13.2{r0}, t.15.2{r2}
        add  r1, r3
        adc  r0, r2
        ; load pos2.1{r2}, [t.13.2{r0}]
        lde  r2, @rr0
        incw r0
        lde  r3, @rr0
        decw r0
        ; move t.16.1{r0}, pos1.2{r9}
        ld   r0, r9
        ld   r1, r10
        ; xor t.16.1{r0}, pos2.1{r2}
        xor  r0, r2
        xor  r1, r3
        ; and result.1{r0}, 32767
        and  r0, #%7f
        ; 195:4 if result != 0
        ; branch result.1{r0} notequals 0: for_39_continue
        cp   r1, #%00
        jr   ne, for_39_continue
        cp   r0, #%00
        jr   ne, for_39_continue
        ; 199:4 if pos1 & -32768 == 0
        ; move t.17.1{r0}, pos1.2{r9}
        ld   r0, r9
        ld   r1, r10
        ; and t.17.1{r0}, -32768
        clr  r1
        and  r0, #%80
        ; branch t.17.1{r0} notequals 0: if_41_end
        cp   r1, #%00
        jr   ne, if_41_end
        cp   r0, #%00
        jr   ne, if_41_end
        ; move pos1.5{r0}, pos1.2{r9}
        ld   r0, r9
        ld   r1, r10
        ; or pos1.5{r0}, -32768
        or  r0, #%80
        ; cast t.19.1{r4}(i16), i.2{r8}(u8)
        ld   r5, r8
        ld   r4, #0
        ; const t.20.1{r6}, 2
        ld   r6, #%00
        ld   r7, #%02
        ; mul t.20.2{r6}, t.19.1{r4}
        ld   %12, r6
        ld   %13, r7
        ld   %14, r4
        ld   %15, r5
        srp  #%10
        call %00BA ; mul
        srp  #%20
        ld   r6, %12
        ld   r7, %13
        ; addrof t.18.1{r4}, positions
        ld   r4, #hi(var_0)
        ld   r5, #lo(var_0)
        ; add t.18.2{r4}, t.20.2{r6}
        add  r5, r7
        adc  r4, r6
        ; store [t.18.2{r4}], pos1.5{r0}
        lde  @rr4, r0
        incw r4
        lde  @rr4, r1
        decw r4
        ; addrof a.22.1{r4}, daleksAlive
        ld   r4, #hi(var_2)
        ld   r5, #lo(var_2)
        ; load t.23.1{r6}, [a.22.1{r4}]
        lde  r6, @rr4
        ; move t.21.1{r4}, t.23.1{r6}
        ld   r4, r6
        ; sub t.21.1{r4}, 1
        dec  r4
        ; addrof a.24.1{r6}, daleksAlive
        ld   r6, #hi(var_2)
        ld   r7, #lo(var_2)
        ; store [a.24.1{r6}], t.21.1{r4}
        lde  @rr6, r4
        ; move pos1.4{r9}, pos1.5{r0}
        ld   r10, r1
        ld   r9, r0
if_41_end:
        ; 204:4 if pos2 & -32768 == 0
        ; move t.25.1{r0}, pos2.1{r2}
        ld   r0, r2
        ld   r1, r3
        ; and t.25.1{r0}, -32768
        clr  r1
        and  r0, #%80
        ; branch t.25.1{r0} notequals 0: if_42_end
        cp   r1, #%00
        jr   ne, if_42_end
        cp   r0, #%00
        jr   ne, if_42_end
        ; move pos2.3{r0}, pos2.1{r2}
        ld   r0, r2
        ld   r1, r3
        ; or pos2.3{r0}, -32768
        or  r0, #%80
        ; cast t.27.1{r2}(i16), j.2{r11}(u8)
        ld   r3, r11
        ld   r2, #0
        ; const t.28.1{r4}, 2
        ld   r4, #%00
        ld   r5, #%02
        ; mul t.28.2{r4}, t.27.1{r2}
        ld   %12, r4
        ld   %13, r5
        ld   %14, r2
        ld   %15, r3
        srp  #%10
        call %00BA ; mul
        srp  #%20
        ld   r4, %12
        ld   r5, %13
        ; addrof t.26.1{r2}, positions
        ld   r2, #hi(var_0)
        ld   r3, #lo(var_0)
        ; add t.26.2{r2}, t.28.2{r4}
        add  r3, r5
        adc  r2, r4
        ; store [t.26.2{r2}], pos2.3{r0}
        lde  @rr2, r0
        incw r2
        lde  @rr2, r1
        decw r2
        ; addrof a.30.1{r0}, daleksAlive
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.31.1{r2}, [a.30.1{r0}]
        lde  r2, @rr0
        ; move t.29.1{r0}, t.31.1{r2}
        ld   r0, r2
        ; sub t.29.1{r0}, 1
        dec  r0
        ; addrof a.32.1{r2}, daleksAlive
        ld   r2, #hi(var_2)
        ld   r3, #lo(var_2)
        ; store [a.32.1{r2}], t.29.1{r0}
        lde  @rr2, r0
if_42_end:
        ; move pos.1{r1}, pos1.4{r9}
        ld   r1, r9
        ld   r2, r10
        ; and pos.1{r1}, 32767
        and  r1, #%7f
        ; 210:4 if pos != playerPos
        ; addrof a.33.1{r4}, playerPos
        ld   r4, #hi(var_3)
        ld   r5, #lo(var_3)
        ; load t.34.1{r6}, [a.33.1{r4}]
        lde  r6, @rr4
        incw r4
        lde  r7, @rr4
        decw r4
        ; branch pos.1{r1} equals t.34.1{r6}: for_39_continue
        cp   r2, r7
        jr   ne, .notEquals19
        cp   r1, r6
        jr   eq, for_39_continue
.notEquals19:
        ; const arg.0.0{r0}, 59
        ld   r0, #%3b
        ; call drawObject_Pu8_Pi16[arg.0.0{r0}, pos.1{r1}]
        call drawObject_Pu8_Pi16
for_39_continue:
        ; move j.4{r0}, j.2{r11}
        ld   r0, r11
        ; add j.4{r0}, 1
        inc  r0
        ; move j.2{r11}, j.4{r0}
        ld   r11, r0
for_39:
        ; addrof a.11.1{r0}, dalekCount
        ld   r0, #hi(var_1)
        ld   r1, #lo(var_1)
        ; load t.12.1{r2}, [a.11.1{r0}]
        lde  r2, @rr0
        ; branch j.2{r11} lt t.12.1{r2}: for_39_body
        cp   r11, r2
        jr   ult, for_39_body
        ; move i.4{r0}, i.2{r8}
        ld   r0, r8
        ; add i.4{r0}, 1
        inc  r0
        ; move i.2{r8}, i.4{r0}
        ld   r8, r0
for_38:
        ; addrof a.6.1{r0}, dalekCount
        ld   r0, #hi(var_1)
        ld   r1, #lo(var_1)
        ; load t.7.1{r2}, [a.6.1{r0}]
        lde  r2, @rr0
        ; branch i.2{r8} lt t.7.1{r2}: for_38_body
        cp   r8, r2
        jr   ult, for_38_body
        ; restore clobbered non-volatile registers
        pop  r11
        pop  r10
        pop  r9
        pop  r8
        ret

        ; void hideAllDaleks
hideAllDaleks:
        ; save clobbered non-volatile registers
        push r8
        ; const i.1{r0}, 0
        ld   r0, #%00
        ; 218:2 for i < dalekCount
        ; move i.2{r8}, i.1{r0}
        ld   r8, r0
        jr   for_44

for_44_body:
        ; cast t.5.1{r0}(i16), i.2{r8}(u8)
        ld   r1, r8
        ld   r0, #0
        ; const t.6.1{r2}, 2
        ld   r2, #%00
        ld   r3, #%02
        ; mul t.6.2{r2}, t.5.1{r0}
        ld   %12, r2
        ld   %13, r3
        ld   %14, r0
        ld   %15, r1
        srp  #%10
        call %00BA ; mul
        srp  #%20
        ld   r2, %12
        ld   r3, %13
        ; addrof t.4.1{r0}, positions
        ld   r0, #hi(var_0)
        ld   r1, #lo(var_0)
        ; add t.4.2{r0}, t.6.2{r2}
        add  r1, r3
        adc  r0, r2
        ; load pos.1{r2}, [t.4.2{r0}]
        lde  r2, @rr0
        incw r0
        lde  r3, @rr0
        decw r0
        ; 220:3 if pos & -32768 != 0
        ; move t.7.1{r0}, pos.1{r2}
        ld   r0, r2
        ld   r1, r3
        ; and t.7.1{r0}, -32768
        clr  r1
        and  r0, #%80
        ; branch t.7.1{r0} notequals 0: for_44_continue
        cp   r1, #%00
        jr   ne, for_44_continue
        cp   r0, #%00
        jr   ne, for_44_continue
        ; move pos.1{r1}, pos.1{r2}
        ld   r1, r2
        ld   r2, r3
        ; const arg.0.0{r0}, 32
        ld   r0, #%20
        ; call drawObject_Pu8_Pi16[arg.0.0{r0}, pos.1{r1}]
        call drawObject_Pu8_Pi16
for_44_continue:
        ; move i.4{r0}, i.2{r8}
        ld   r0, r8
        ; add i.4{r0}, 1
        inc  r0
        ; move i.2{r8}, i.4{r0}
        ld   r8, r0
for_44:
        ; addrof a.2.1{r0}, dalekCount
        ld   r0, #hi(var_1)
        ld   r1, #lo(var_1)
        ; load t.3.1{r2}, [a.2.1{r0}]
        lde  r2, @rr0
        ; branch i.2{r8} lt t.3.1{r2}: for_44_body
        cp   r8, r2
        jr   ult, for_44_body
        ; restore clobbered non-volatile registers
        pop  r8
        ret

        ; bool moveDaleks
        ; var pos.6 (i16): SP+9
moveDaleks:
        decw SPH
        decw SPH
        ; save clobbered non-volatile registers
        push r8
        push r9
        push r10
        push r11
        push r12
        push r13
        push r14
        push r15
        push %30
        ; call hideAllDaleks[]
        call hideAllDaleks
        ; addrof a.7.1{r0}, playerPos
        ld   r0, #hi(var_3)
        ld   r1, #lo(var_3)
        ; load t.8.1{r2}, [a.7.1{r0}]
        lde  r2, @rr0
        incw r0
        lde  r3, @rr0
        decw r0
        ; move t.8.1{r0}, t.8.1{r2}
        ld   r0, r2
        ld   r1, r3
        ; call playerX.1{r0} = posToX_Pi16[t.8.1{r0}] -> u8
        call posToX_Pi16
        ; move playerX.1{r8}, playerX.1{r0}
        ld   r8, r0
        ; addrof a.9.1{r0}, playerPos
        ld   r0, #hi(var_3)
        ld   r1, #lo(var_3)
        ; load t.10.1{r2}, [a.9.1{r0}]
        lde  r2, @rr0
        incw r0
        lde  r3, @rr0
        decw r0
        ; move t.10.1{r0}, t.10.1{r2}
        ld   r0, r2
        ld   r1, r3
        ; call playerY.1{r0} = posToY_Pi16[t.10.1{r0}] -> u8
        call posToY_Pi16
        ; move playerY.1{r9}, playerY.1{r0}
        ld   r9, r0
        ; const alive.1{r0}, 1
        ld   r0, #%01
        ; const i.1{r1}, 0
        ld   r1, #%00
        ; 235:2 for i < dalekCount
        ; move alive.2{r10}, alive.1{r0}
        ld   r10, r0
        ; move i.2{r11}, i.1{r1}
        ld   r11, r1
        jr   for_46

for_46_body:
        ; cast t.14.1{r0}(i16), i.2{r11}(u8)
        ld   r1, r11
        ld   r0, #0
        ; const t.15.1{r2}, 2
        ld   r2, #%00
        ld   r3, #%02
        ; mul t.15.2{r2}, t.14.1{r0}
        ld   %12, r2
        ld   %13, r3
        ld   %14, r0
        ld   %15, r1
        srp  #%10
        call %00BA ; mul
        srp  #%20
        ld   r2, %12
        ld   r3, %13
        ; addrof t.13.1{r0}, positions
        ld   r0, #hi(var_0)
        ld   r1, #lo(var_0)
        ; add t.13.2{r0}, t.15.2{r2}
        add  r1, r3
        adc  r0, r2
        ; load pos.1{r12}, [t.13.2{r0}]
        lde  r12, @rr0
        incw r0
        lde  r13, @rr0
        decw r0
        ; 237:3 if pos & -32768 != 0
        ; move t.16.1{r0}, pos.1{r12}
        ld   r0, r12
        ld   r1, r13
        ; and t.16.1{r0}, -32768
        clr  r1
        and  r0, #%80
        ; branch t.16.1{r0} notequals 0: for_46_continue
        cp   r1, #%00
        jr   ne, for_46_continue
        cp   r0, #%00
        jr   ne, for_46_continue
        ; move pos.1{r0}, pos.1{r12}
        ld   r0, r12
        ld   r1, r13
        ; call x.1{r0} = posToX_Pi16[pos.1{r0}] -> u8
        call posToX_Pi16
        ; move x.1{r16}, x.1{r0}
        ld   %30, r0
        ; move pos.1{r0}, pos.1{r12}
        ld   r0, r12
        ld   r1, r13
        ; call y.1{r0} = posToY_Pi16[pos.1{r0}] -> u8
        call posToY_Pi16
        ; 243:3 if x < playerX
        ; branch x.1{r16} lt playerX.1{r8}: if_48_then
        cp   %30, r8
        jr   ult, if_48_then
        ; branch x.1{r16} lteq playerX.1{r8}: moveDaleks.no_critical_edge_22, if_49_then
        cp   %30, r8
        jr   ule, moveDaleks.no_critical_edge_22
        jr   if_49_then

if_48_then:
        ; move pos.2{r1}, pos.1{r12}
        ld   r1, r12
        ld   r2, r13
        ; add pos.2{r1}, 1
        add  r2, #%01
        adc  r1, #%00
        jr   if_48_end

moveDaleks.no_critical_edge_22:
        ; move pos.3{r1}, pos.1{r12}
        ld   r1, r12
        ld   r2, r13
        jr   if_48_end

if_49_then:
        ; move pos.4{r1}, pos.1{r12}
        ld   r1, r12
        ld   r2, r13
        ; sub pos.4{r1}, 1
        sub  r2, #%01
        sbc  r1, #%00
if_48_end:
        ; branch y.1{r0} lt playerY.1{r9}: if_50_then
        cp   r0, r9
        jr   ult, if_50_then
        ; branch y.1{r0} lteq playerY.1{r9}: if_50_end, if_51_then
        cp   r0, r9
        jr   ule, if_50_end
        jr   if_51_then

if_50_then:
        ; move pos.5{r0}, pos.3{r1}
        ld   r0, r1
        ld   r1, r2
        ; add pos.5{r0}, 256
        add  r1, #%00
        adc  r0, #%01
        ; move pos.6{r1}, pos.5{r0}
        ld   r2, r1
        ld   r1, r0
        jr   if_50_end

if_51_then:
        ; move pos.7{r0}, pos.3{r1}
        ld   r0, r1
        ld   r1, r2
        ; sub pos.7{r0}, 256
        sub  r1, #%00
        sbc  r0, #%01
        ; move pos.6{r1}, pos.7{r0}
        ld   r2, r1
        ld   r1, r0
if_50_end:
        ; cast t.18.1{r3}(i16), i.2{r11}(u8)
        ld   r4, r11
        ld   r3, #0
        ; const t.19.1{r5}, 2
        ld   r5, #%00
        ld   r6, #%02
        ; mul t.19.2{r5}, t.18.1{r3}
        ld   %12, r5
        ld   %13, r6
        ld   %14, r3
        ld   %15, r4
        srp  #%10
        call %00BA ; mul
        srp  #%20
        ld   r5, %12
        ld   r6, %13
        ; addrof t.17.1{r12}, positions
        ld   r12, #hi(var_0)
        ld   r13, #lo(var_0)
        ; add t.17.2{r12}, t.19.2{r5}
        add  r13, r6
        adc  r12, r5
        ; move pos.6{r3}, pos.6{r1}
        ld   r4, r2
        ld   r3, r1
        ; store [t.17.2{r12}], pos.6{r3}
        lde  @rr12, r3
        incw r12
        lde  @rr12, r4
        decw r12
        ; 258:3 if pos == playerPos
        ; addrof a.20.1{r0}, playerPos
        ld   r0, #hi(var_3)
        ld   r1, #lo(var_3)
        ; load t.21.1{r5}, [a.20.1{r0}]
        lde  r5, @rr0
        incw r0
        lde  r6, @rr0
        decw r0
        ; branch pos.6{r3} equals t.21.1{r5}: if_52_then
        cp   r4, r6
        jr   ne, .notEquals20
        cp   r3, r5
        jr   eq, if_52_then
.notEquals20:
        ; move pos.6{r1}, pos.6{r3}
        ld   r1, r3
        ld   r2, r4
        ; const arg.5.0{r0}, 65
        ld   r0, #%41
        ; call drawObject_Pu8_Pi16[arg.5.0{r0}, pos.6{r1}]
        call drawObject_Pu8_Pi16
        jr   for_46_continue

if_52_then:
        ; addrof memVarAddr{r14}, pos.6
        ld   r14, SPH
        ld   r15, SPL
        add  r15, #%09
        adc  r14, #%00
        ; store [memVarAddr{r14}], pos.6{r3}
        lde  @rr14, r3
        incw r14
        lde  @rr14, r4
        decw r14
        ; branch alive.2{r10} equals 0: for_46_continue
        cp   r10, #%00
        jr   eq, for_46_continue
        ; const alive.6{r10}, 0
        ld   r10, #%00
        ; move pos.6{r1}, pos.6{r3}
        ld   r1, r3
        ld   r2, r4
        ; const arg.6.0{r0}, 43
        ld   r0, #%2b
        ; call drawObject_Pu8_Pi16[arg.6.0{r0}, pos.6{r1}]
        call drawObject_Pu8_Pi16
for_46_continue:
        ; move i.4{r0}, i.2{r11}
        ld   r0, r11
        ; add i.4{r0}, 1
        inc  r0
        ; move i.2{r11}, i.4{r0}
        ld   r11, r0
for_46:
        ; addrof a.11.1{r0}, dalekCount
        ld   r0, #hi(var_1)
        ld   r1, #lo(var_1)
        ; load t.12.1{r2}, [a.11.1{r0}]
        lde  r2, @rr0
        ; branch i.2{r11} lt t.12.1{r2}: for_46_body
        cp   r11, r2
        jr   ult, for_46_body
        ; call detectCollisions[]
        call detectCollisions
        ; 270:15 return alive && daleksAlive > 0
        ; 270:15 logic and
        ; move t.22.1{r0}, alive.2{r10}
        ld   r0, r10
        ; branch t.22.1{r0} equals 0: moveDaleks_ret
        cp   r0, #%00
        jr   eq, moveDaleks_ret
        ; addrof a.23.1{r0}, daleksAlive
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.24.1{r2}, [a.23.1{r0}]
        lde  r2, @rr0
        ; gt t.22.3{r0}, t.24.1{r2}, 0
        cp   r2, #%00
        jr   ugt, .ugt21
        ld   r0, #0  ; false
        jr   .21
.ugt21:
        ld   r0, #1
.21:
moveDaleks_ret:
        ; restore clobbered non-volatile registers
        pop  %30
        pop  r15
        pop  r14
        pop  r13
        pop  r12
        pop  r11
        pop  r10
        pop  r9
        pop  r8
        incw SPH
        incw SPH
        ret

        ; void printDaleksLeft
printDaleksLeft:
        ; const arg.0.0{r0}, 0
        ld   r0, #%00
        ld   r1, #%00
        ; const arg.0.1{r2}, 20
        ld   r2, #%00
        ld   r3, #%14
        ; call setCursor_Pi16_Pi16[arg.0.0{r0}, arg.0.1{r2}]
        call setCursor_Pi16_Pi16
        ; addrof a.0.1{r0}, daleksAlive
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.1.1{r2}, [a.0.1{r0}]
        lde  r2, @rr0
        ; move t.1.1{r0}, t.1.1{r2}
        ld   r0, r2
        ; call printUint_Pu8[t.1.1{r0}]
        call printUint_Pu8
        ; const arg.2.0{r0}, 32
        ld   r0, #%20
        ; call printChar_Pu8[arg.2.0{r0}]
        call printChar_Pu8
        ret

        ; void main
main:
        ; save clobbered non-volatile registers
        push r8
        push r9
        push r10
        ; begin initialize global variables
        ; const t.10.1{r0}, 0
        ld   r0, #%00
        ; addrof a.11.1{r2}, dalekCount
        ld   r2, #hi(var_1)
        ld   r3, #lo(var_1)
        ; store [a.11.1{r2}], t.10.1{r0}
        lde  @rr2, r0
        ; addrof a.13.1{r2}, daleksAlive
        ld   r2, #hi(var_2)
        ld   r3, #lo(var_2)
        ; store [a.13.1{r2}], t.12.1{r0}
        lde  @rr2, r0
        ; const t.14.1{r0}, 0
        ld   r0, #%00
        ld   r1, #%00
        ; addrof a.15.1{r2}, playerPos
        ld   r2, #hi(var_3)
        ld   r3, #lo(var_3)
        ; store [a.15.1{r2}], t.14.1{r0}
        lde  @rr2, r0
        incw r2
        lde  @rr2, r1
        decw r2
        ; end initialize global variables
        ; const arg.0.0{r0}, 7439742
        ld   r0, #%00
        ld   r1, #%71
        ld   r2, #%85
        ld   r3, #%7e
        ; call initRandom_Pi32[arg.0.0{r0}]
        call initRandom_Pi32
        ; const arg.1.0{r0}, 12
        ld   r0, #%0c
        ; call printChar_Pu8[arg.1.0{r0}]
        call printChar_Pu8
        ; const t.16.1{r0}, [string-0]
        ld   r0, #hi(string_0)
        ld   r1, #lo(string_0)
        ; call printString_P_pu8[t.16.1{r0}]
        call printString_P_pu8
        ; const left.1{r8}, 35
        ld   r8, #%00
        ld   r9, #%23
        ; move left.1{r2}, left.1{r8}
        ld   r2, r8
        ld   r3, r9
        ; const arg.3.0{r0}, 2
        ld   r0, #%00
        ld   r1, #%02
        ; call setCursor_Pi16_Pi16[arg.3.0{r0}, left.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.17.1{r0}, [string-1]
        ld   r0, #hi(string_1)
        ld   r1, #lo(string_1)
        ; call printString_P_pu8[t.17.1{r0}]
        call printString_P_pu8
        ; move left.1{r2}, left.1{r8}
        ld   r2, r8
        ld   r3, r9
        ; const arg.5.0{r0}, 3
        ld   r0, #%00
        ld   r1, #%03
        ; call setCursor_Pi16_Pi16[arg.5.0{r0}, left.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.18.1{r0}, [string-2]
        ld   r0, #hi(string_2)
        ld   r1, #lo(string_2)
        ; call printString_P_pu8[t.18.1{r0}]
        call printString_P_pu8
        ; move left.1{r2}, left.1{r8}
        ld   r2, r8
        ld   r3, r9
        ; const arg.7.0{r0}, 4
        ld   r0, #%00
        ld   r1, #%04
        ; call setCursor_Pi16_Pi16[arg.7.0{r0}, left.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.19.1{r0}, [string-3]
        ld   r0, #hi(string_3)
        ld   r1, #lo(string_3)
        ; call printString_P_pu8[t.19.1{r0}]
        call printString_P_pu8
        ; move left.1{r2}, left.1{r8}
        ld   r2, r8
        ld   r3, r9
        ; const arg.9.0{r0}, 6
        ld   r0, #%00
        ld   r1, #%06
        ; call setCursor_Pi16_Pi16[arg.9.0{r0}, left.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.20.1{r0}, [string-4]
        ld   r0, #hi(string_4)
        ld   r1, #lo(string_4)
        ; call printString_P_pu8[t.20.1{r0}]
        call printString_P_pu8
        ; move left.1{r2}, left.1{r8}
        ld   r2, r8
        ld   r3, r9
        ; const arg.11.0{r0}, 7
        ld   r0, #%00
        ld   r1, #%07
        ; call setCursor_Pi16_Pi16[arg.11.0{r0}, left.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.21.1{r0}, [string-5]
        ld   r0, #hi(string_5)
        ld   r1, #lo(string_5)
        ; call printString_P_pu8[t.21.1{r0}]
        call printString_P_pu8
        ; const initialDalekCount.1{r0}, 8
        ld   r0, #%08
        ; 297:2 while true
        ; move initialDalekCount.2{r8}, initialDalekCount.1{r0}
        ld   r8, r0
        jr   while_55

for_56_body:
        ; call pos.1{r0} = spawnDalek[] -> i16
        call spawnDalek
        ; move pos.1{r1}, pos.1{r0}
        ld   r2, r1
        ld   r1, r0
        ; const arg.14.0{r0}, 65
        ld   r0, #%41
        ; call drawObject_Pu8_Pi16[arg.14.0{r0}, pos.1{r1}]
        call drawObject_Pu8_Pi16
        ; move i.3{r0}, i.2{r9}
        ld   r0, r9
        ; sub i.3{r0}, 1
        dec  r0
        ; move i.2{r9}, i.3{r0}
        ld   r9, r0
for_56:
        ; branch i.2{r9} lteq 0: while_57, for_56_body
        cp   r9, #%00
        jr   ule, while_57
        jr   for_56_body

if_58_end:
        ; 316:4 if !moveDaleks([])
        ; call t.29.1{r0} = moveDaleks[] -> bool
        call moveDaleks
        ; branch t.29.1{r0} equals 0: while_57_break, while_57
        cp   r0, #%00
        jr   eq, while_57_break
while_57:
        ; call printDaleksLeft[]
        call printDaleksLeft
        ; 312:4 if !movePlayer([])
        ; call t.28.1{r0} = movePlayer[] -> bool
        call movePlayer
        ; branch t.28.1{r0} notequals 0: if_58_end, while_57_break
        cp   r0, #%00
        jr   ne, if_58_end
while_57_break:
        ; call printDaleksLeft[]
        call printDaleksLeft
        ; 323:3 if daleksAlive > 0
        ; addrof a.30.1{r0}, daleksAlive
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.31.1{r2}, [a.30.1{r0}]
        lde  r2, @rr0
        ; branch t.31.1{r2} gt 0: if_60_then
        cp   r2, #%00
        jr   ugt, if_60_then
        ; const top.1{r9}, 7
        ld   r9, #%07
        ; const left.2{r10}, 7
        ld   r10, #%07
        ; move left.2{r0}, left.2{r10}
        ld   r0, r10
        ; move top.1{r1}, top.1{r9}
        ld   r1, r9
        ; const arg.19.2{r2}, 19
        ld   r2, #%13
        ; const arg.19.3{r3}, 4
        ld   r3, #%04
        ; call drawBox_Pu8_Pu8_Pu8_Pu8[left.2{r0}, top.1{r1}, arg.19.2{r2}, arg.19.3{r3}]
        call drawBox_Pu8_Pu8_Pu8_Pu8
        ; add top.2{r9}, 2
        add  r9, #%02
        ; move left.3{r10}, left.3{r9}
        ld   r10, r9
        ; cast t.38.1{r0}(i16), top.2{r9}(u8)
        ld   r1, r9
        ld   r0, #0
        ; move t.39.1{r2}, t.39.1{r0}
        ld   r3, r1
        ld   r2, r0
        ; call setCursor_Pi16_Pi16[t.38.1{r0}, t.39.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.40.1{r0}, [string-8]
        ld   r0, #hi(string_8)
        ld   r1, #lo(string_8)
        ; call printString_P_pu8[t.40.1{r0}]
        call printString_P_pu8
        ; move top.3{r0}, top.2{r9}
        ld   r0, r9
        ; add top.3{r0}, 1
        inc  r0
        ; move left.4{r1}, left.3{r10}
        ld   r1, r10
        ; add left.4{r1}, 6
        add  r1, #%06
        ; cast t.41.1{r2}(i16), top.3{r0}(u8)
        ld   r3, r0
        ld   r2, #0
        ; cast t.42.1{r4}(i16), left.4{r1}(u8)
        ld   r5, r1
        ld   r4, #0
        ; move t.41.1{r0}, t.41.1{r2}
        ld   r0, r2
        ld   r1, r3
        ; move t.42.1{r2}, t.42.1{r4}
        ld   r2, r4
        ld   r3, r5
        ; call setCursor_Pi16_Pi16[t.41.1{r0}, t.42.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.43.1{r0}, [string-7]
        ld   r0, #hi(string_7)
        ld   r1, #lo(string_7)
        ; call printString_P_pu8[t.43.1{r0}]
        call printString_P_pu8
        ; call key.1{r0} = getChar[] -> i16
        call getChar
        ; 355:4 if key == 27
        ; branch key.1{r0} equals 27: while_55_break, if_62_end
        cp   r1, #%1b
        jr   ne, .notEquals22
        cp   r0, #%00
        jr   eq, while_55_break
.notEquals22:
        jr   if_62_end

if_60_then:
        ; const top.4{r8}, 7
        ld   r8, #%07
        ; const left.5{r9}, 9
        ld   r9, #%09
        ; move left.5{r0}, left.5{r9}
        ld   r0, r9
        ; move top.4{r1}, top.4{r8}
        ld   r1, r8
        ; const arg.25.2{r2}, 16
        ld   r2, #%10
        ; const arg.25.3{r3}, 4
        ld   r3, #%04
        ; call drawBox_Pu8_Pu8_Pu8_Pu8[left.5{r0}, top.4{r1}, arg.25.2{r2}, arg.25.3{r3}]
        call drawBox_Pu8_Pu8_Pu8_Pu8
        ; add top.5{r8}, 2
        add  r8, #%02
        ; add left.6{r9}, 2
        add  r9, #%02
        ; cast t.32.1{r0}(i16), top.5{r8}(u8)
        ld   r1, r8
        ld   r0, #0
        ; cast t.33.1{r2}(i16), left.6{r9}(u8)
        ld   r3, r9
        ld   r2, #0
        ; call setCursor_Pi16_Pi16[t.32.1{r0}, t.33.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.34.1{r0}, [string-6]
        ld   r0, #hi(string_6)
        ld   r1, #lo(string_6)
        ; call printString_P_pu8[t.34.1{r0}]
        call printString_P_pu8
        ; move top.6{r0}, top.5{r8}
        ld   r0, r8
        ; add top.6{r0}, 1
        inc  r0
        ; move left.7{r1}, left.6{r9}
        ld   r1, r9
        ; add left.7{r1}, 3
        add  r1, #%03
        ; cast t.35.1{r2}(i16), top.6{r0}(u8)
        ld   r3, r0
        ld   r2, #0
        ; cast t.36.1{r4}(i16), left.7{r1}(u8)
        ld   r5, r1
        ld   r4, #0
        ; move t.35.1{r0}, t.35.1{r2}
        ld   r0, r2
        ld   r1, r3
        ; move t.36.1{r2}, t.36.1{r4}
        ld   r2, r4
        ld   r3, r5
        ; call setCursor_Pi16_Pi16[t.35.1{r0}, t.36.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.37.1{r0}, [string-7]
        ld   r0, #hi(string_7)
        ld   r1, #lo(string_7)
        ; call printString_P_pu8[t.37.1{r0}]
        call printString_P_pu8
        ; call key.2{r0} = getChar[] -> i16
        call getChar
        ; 336:4 if key == 27
        ; branch key.2{r0} equals 27: while_55_break, if_61_end
        cp   r1, #%1b
        jr   ne, .notEquals23
        cp   r0, #%00
        jr   eq, while_55_break
.notEquals23:
        jr   if_61_end

if_62_end:
        ; move initialDalekCount.6{r0}, initialDalekCount.2{r8}
        ld   r0, r8
        ; add initialDalekCount.6{r0}, 4
        add  r0, #%04
        ; 360:4 if initialDalekCount > 40
        ; branch initialDalekCount.6{r0} lteq 40: main.no_critical_edge_18, if_63_then
        cp   r0, #%28
        jr   ule, main.no_critical_edge_18
        jr   if_63_then

if_61_end:
        ; const initialDalekCount.7{r0}, 8
        ld   r0, #%08
        ; move initialDalekCount.2{r8}, initialDalekCount.7{r0}
        ld   r8, r0
        jr   while_55

main.no_critical_edge_18:
        ; move initialDalekCount.2{r8}, initialDalekCount.6{r0}
        ld   r8, r0
        jr   while_55

if_63_then:
        ; const initialDalekCount.8{r0}, 40
        ld   r0, #%28
        ; move initialDalekCount.2{r8}, initialDalekCount.8{r0}
        ld   r8, r0
while_55:
        ; call drawOutline[]
        call drawOutline
        ; call t.22.1{r0} = randomPos[] -> i16
        call randomPos
        ; addrof a.23.1{r2}, playerPos
        ld   r2, #hi(var_3)
        ld   r3, #lo(var_3)
        ; store [a.23.1{r2}], t.22.1{r0}
        lde  @rr2, r0
        incw r2
        lde  @rr2, r1
        decw r2
        ; const t.24.1{r0}, 0
        ld   r0, #%00
        ; addrof a.25.1{r2}, dalekCount
        ld   r2, #hi(var_1)
        ld   r3, #lo(var_1)
        ; store [a.25.1{r2}], t.24.1{r0}
        lde  @rr2, r0
        ; addrof a.27.1{r2}, daleksAlive
        ld   r2, #hi(var_2)
        ld   r3, #lo(var_2)
        ; store [a.27.1{r2}], t.26.1{r0}
        lde  @rr2, r0
        ; move i.1{r0}, initialDalekCount.2{r8}
        ld   r0, r8
        ; 304:3 for i > 0
        ; move i.2{r9}, i.1{r0}
        ld   r9, r0
        jr   for_56

while_55_break:
        ; const arg.33.0{r0}, 18
        ld   r0, #%00
        ld   r1, #%12
        ; const arg.33.1{r2}, 0
        ld   r2, #%00
        ld   r3, #%00
        ; call setCursor_Pi16_Pi16[arg.33.0{r0}, arg.33.1{r2}]
        call setCursor_Pi16_Pi16
        ; restore clobbered non-volatile registers
        pop  r10
        pop  r9
        pop  r8
        ret

        ; void printString_P_pu8
printString_P_pu8:
        ld   r2, r0
        ld   r3, r1
        jr   .loop
.print:
        call printChar_Pu8
        incw r2
.loop:
        lde  r0, @rr2
        or   r0, r0
        jr   nz, .print
        ret

        ; void printChar_Pu8
printChar_Pu8:
        cp    r0, #%0a
        jr    ne, .1
        ld    r0, #%0d
.1:
        ld    %15, r0
        jp    %0818

        ; void printUint_Pi32
printUint_Pi32:
        ld   r4, #1
        ld   r5, #%28
        ld   r6, #8
.push:
        push @r5
        inc  r5
        djnz r6, .push
        ; result
        clr     r11
        clr     r12
        clr     r13
        clr     r14
        clr     r15
        ; summand (bcd-shifted power of 2)
        clr     r6
        clr     r7
        clr     r8
        clr     r9
        ld      r10, #1
        ; counter
        ld      r5, #%20
.1:
        sra     r0
        rrc     r1
        rrc     r2
        rrc     r3
        jr      nc, .2
        add     r15, r10
        da      r15
        adc     r14, r9
        da      r14
        adc     r13, r8
        da      r13
        adc     r12, r7
        da      r12
        adc     r11, r6
        da      r11
.2:
        add     r10, r10
        da      r10
        adc     r9, r9
        da      r9
        adc     r8, r8
        da      r8
        adc     r7, r7
        da      r7
        adc     r6, r6
        da      r6
        djnz    r5, .1
        ld      r6, #%2b
        ; counter
        ld      r7, #10
.loop:
        ld      r5, @r6
        tm      r7, #1
        jr      nz, .4
        swap    r5
.4:
        and     r5, #%0f
        or      r4, r4
        jr      z, .5
        cp      r7, #1
        jr      eq, .5
        or      r5, r5
        jr      z, .6
        clr     r4
.5:
        ld      %15, r5
        add     %15, #'0'
        call    %0818
.6:
        tm      r7, #1
        jr      z, .7
        inc     r6
.7:
        djnz    r7, .loop
        ld   r5, #%2f
        ld   r6, #8
.pop:
        pop  @r5
        dec  r5
        djnz r6, .pop
        ret

        ; void setCursor_Pi16_Pi16
setCursor_Pi16_Pi16:
        ld   %5b, r3
        ld   %5c, r1
        ret

        ; i16 getChar
getChar:
        call %081e
        ld   r0, #0
        ld   r1, %13
        ret

        ; void initRandom_Pi32
initRandom_Pi32:
        ld   %74, r0
        ld   %75, r1
        ld   %76, r2
        ld   %77, r3
        ld   r0, #%F7
        ld   r1, #%A8
        ld   r2, #%74
        ld   r3, #4
.1:
        ldei @rr0, @r2
        djnz r3, .1
        ret

        ; i16 random16
random16:
        call %0836
        ld   r0, %74
        ld   r1, %75
        and  r0, #%7f
        ret

        ; variable 0: positions[] (i16*/80)
var_0:
        .data %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00
        .data %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00
        .data %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00
        ; variable 1: dalekCount (u8/1)
var_1:
        .data %00
        ; variable 2: daleksAlive (u8/1)
var_2:
        .data %00
        ; variable 3: playerPos (i16/2)
var_3:
        .data %00 %00

string_0:
        .data "Dalek" %00
string_1:
        .data "QWE" %00
string_2:
        .data "A D" %00
string_3:
        .data "ZXC" %00
string_4:
        .data "Stay" %00
string_5:
        .data "Telep" %00
string_6:
        .data "You've died :(" %00
string_7:
        .data "ESC -> exit" %00
string_8:
        .data "Level finished :)" %00

