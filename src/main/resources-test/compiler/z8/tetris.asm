        .const  RP    = %FD
        .const  SPH   = %FE
        .const  SPL   = %FF

        .org %e000

        srp  #%20
        jr   main

        ; void printUint_Pi16
        ; arg number (i16): r0
printUint_Pi16:
        ; cast t.1.1{r0}(i32), param.number{r0}(i16)
        ld   r3, r1
        ld   r2, r0
        ld   r1, r2
        rl   r1
        sbc  r1, r1
        sbc  r0, r0
        ; call printUint_Pi32[t.1.1{r0}]
        call printUint_Pi32
        ret

        ; u8 shapeCell_Pu8_Pu8_Pu8
        ; arg piece (u8): r0
        ; arg rotation (u8): r1
        ; arg index (u8): r2
shapeCell_Pu8_Pu8_Pu8:
        ; shiftleft t.12.1{r0}, 2
        add r0, r0
        add r0, r0
        ; add t.11.1{r0}, param.index{r2}
        add  r0, r2
        ; cast t.10.1{r2}(i16), t.11.1{r0}(u8)
        ld   r3, r0
        ld   r2, #0
        ; addrof a.13.1{r4}, shapeData
        ld   r4, #hi(var_1)
        ld   r5, #lo(var_1)
        ; load t.9.1{r6}, [a.13.1{r4}]
        lde  r6, @rr4
        incw r4
        lde  r7, @rr4
        decw r4
        ; move t.9.2{r4}, t.9.1{r6}
        ld   r4, r6
        ld   r5, r7
        ; add t.9.2{r4}, t.10.1{r2}
        add  r5, r3
        adc  r4, r2
        ; load t.8.1{r0}, [t.9.2{r4}]
        lde  r0, @rr4
        ; sub cell.1{r0}, 1
        dec  r0
        ; move row.1{r2}, cell.1{r0}
        ld   r2, r0
        ; shiftright row.1{r2}, 2
        rcf
        rrc  r2
        rcf
        rrc  r2
        ; and column.1{r0}, 3
        and  r0, #%03
        ; const turn.1{r3}, 0
        ld   r3, #%00
        ; 60:2 for turn < rotation
        jr   for_1

for_1_body:
        ; const t.14.1{r4}, 3
        ld   r4, #%03
        ; sub column.3{r4}, oldRow.1{r2}
        sub  r4, r2
        ; add turn.3{r3}, 1
        inc  r3
        ; move row.2{r2}, row.3{r0}
        ld   r2, r0
        ; move column.2{r0}, column.3{r4}
        ld   r0, r4
for_1:
        ; branch turn.2{r3} lt param.rotation{r1}: for_1_body
        cp   r3, r1
        jr   ult, for_1_body
        ; 65:20 return row << 2 | column
        ; move t.16.1{r1}, row.2{r2}
        ld   r1, r2
        ; shiftleft t.16.1{r1}, 2
        add r1, r1
        add r1, r1
        ; or t.15.1{r1}, column.2{r0}
        or   r1, r0
        ; move t.15.1{r0}, t.15.1{r1}
        ld   r0, r1
        ret

        ; i8 lowestRow_Pu8_Pu8
        ; arg piece (u8): r0
        ; arg rotation (u8): r1
lowestRow_Pu8_Pu8:
        ; save clobbered non-volatile registers
        push r8
        push r9
        push r10
        push r11
        ; move param.piece{r8}, piece{r0}
        ld   r8, r0
        ; move param.rotation{r9}, rotation{r1}
        ld   r9, r1
        ; const lowest.1{r0}, 0
        ld   r0, #%00
        ; const index.1{r1}, 0
        ld   r1, #%00
        ; 70:2 for index < 4
        ; move lowest.2{r10}, lowest.1{r0}
        ld   r10, r0
        ; move index.2{r11}, index.1{r1}
        ld   r11, r1
        jr   for_2

for_2_body:
        ; move param.piece{r0}, param.piece{r8}
        ld   r0, r8
        ; move param.rotation{r1}, param.rotation{r9}
        ld   r1, r9
        ; move index.2{r2}, index.2{r11}
        ld   r2, r11
        ; call t.6.1{r0} = shapeCell_Pu8_Pu8_Pu8[param.piece{r0}, param.rotation{r1}, index.2{r2}] -> u8
        call shapeCell_Pu8_Pu8_Pu8
        ; shiftright t.5.1{r0}, 2
        rcf
        rrc  r0
        rcf
        rrc  r0
        ; cast row.1{r0}(i8), t.5.1{r0}(u8)
        ; 72:3 if row > lowest
        ; branch row.1{r0} gt lowest.2{r10}: for_2_continue
        cp   r0, r10
        jr   gt, for_2_continue
        ; move lowest.3{r0}, lowest.2{r10}
        ld   r0, r10
for_2_continue:
        ; move index.4{r1}, index.2{r11}
        ld   r1, r11
        ; add index.4{r1}, 1
        inc  r1
        ; move lowest.2{r10}, lowest.3{r0}
        ld   r10, r0
        ; move index.2{r11}, index.4{r1}
        ld   r11, r1
for_2:
        ; branch index.2{r11} lt 4: for_2_body
        cp   r11, #%04
        jr   ult, for_2_body
        ; 76:9 return lowest
        ; move lowest.2{r0}, lowest.2{r10}
        ld   r0, r10
        ; restore clobbered non-volatile registers
        pop  r11
        pop  r10
        pop  r9
        pop  r8
        ret

        ; bool canPlace_Pu8_Pu8_Pi8_Pi8
        ; arg piece (u8): r0
        ; arg rotation (u8): r1
        ; arg x (i8): r2
        ; arg y (i8): r3
canPlace_Pu8_Pu8_Pi8_Pi8:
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
        ; move param.piece{r8}, piece{r0}
        ld   r8, r0
        ; move param.rotation{r9}, rotation{r1}
        ld   r9, r1
        ; move param.x{r10}, x{r2}
        ld   r10, r2
        ; move param.y{r11}, y{r3}
        ld   r11, r3
        ; const width.1{r12}, 10
        ld   r12, #%0a
        ; const height.1{r13}, 16
        ld   r13, #%10
        ; const index.1{r0}, 0
        ld   r0, #%00
        ; 82:2 for index < 4
        ; move index.2{r16}, index.1{r0}
        ld   %30, r0
        jr   for_4

for_4_body:
        ; move param.piece{r0}, param.piece{r8}
        ld   r0, r8
        ; move param.rotation{r1}, param.rotation{r9}
        ld   r1, r9
        ; move index.2{r2}, index.2{r16}
        ld   r2, %30
        ; call cell.1{r0} = shapeCell_Pu8_Pu8_Pu8[param.piece{r0}, param.rotation{r1}, index.2{r2}] -> u8
        call shapeCell_Pu8_Pu8_Pu8
        ; move t.12.1{r1}, cell.1{r0}
        ld   r1, r0
        ; shiftright t.12.1{r1}, 2
        rcf
        rrc  r1
        rcf
        rrc  r1
        ; cast cellRow.1{r1}(i8), t.12.1{r1}(u8)
        ; and t.13.1{r0}, 3
        and  r0, #%03
        ; cast cellColumn.1{r0}(i8), t.13.1{r0}(u8)
        ; move boardX.1{r2}, param.x{r10}
        ld   r2, r10
        ; add boardX.1{r2}, cellColumn.1{r0}
        add  r2, r0
        ; move boardY.1{r0}, param.y{r11}
        ld   r0, r11
        ; add boardY.1{r0}, cellRow.1{r1}
        add  r0, r1
        ; 89:3 if boardX < 0 || boardX >= width || boardY >= height
        ; branch boardX.1{r2} lt 0: if_5_then
        cp   r2, #%00
        jr   lt, if_5_then
        ; branch boardX.1{r2} gteq width.1{r12}: if_5_then
        cp   r2, r12
        jr   ge, if_5_then
        ; branch boardY.1{r0} gteq height.1{r13}: if_5_then
        cp   r0, r13
        jr   ge, if_5_then
        ; branch boardY.1{r0} lt 0: for_4_continue
        cp   r0, #%00
        jr   lt, for_4_continue
        ; 93:4 if [...] != 0
        ; cast t.19.1{r0}(u8), boardY.1{r0}(i8)
        ; mul t.18.1{r0}, 10
        clr  %12
        ld   %13, r0
        ld   %14, #%00
        ld   %15, #%0a
        srp  #%10
        call %00BA ; mul
        srp  #%20
        ld   r0, %13
        ; cast t.20.1{r1}(u8), boardX.1{r2}(i8)
        ld   r1, r2
        ; add t.17.1{r0}, t.20.1{r1}
        add  r0, r1
        ; cast t.16.1{r0}(i16), t.17.1{r0}(u8)
        ld   r1, r0
        ld   r0, #0
        ; addrof t.15.1{r2}, board
        ld   r2, #hi(var_0)
        ld   r3, #lo(var_0)
        ; add t.15.2{r2}, t.16.1{r0}
        add  r3, r1
        adc  r2, r0
        ; load t.14.1{r0}, [t.15.2{r2}]
        lde  r0, @rr2
        ; branch t.14.1{r0} notequals 0: if_9_then, for_4_continue
        cp   r0, #%00
        jr   ne, if_9_then
for_4_continue:
        ; move index.4{r0}, index.2{r16}
        ld   r0, %30
        ; add index.4{r0}, 1
        inc  r0
        ; move index.2{r16}, index.4{r0}
        ld   %30, r0
for_4:
        ; branch index.2{r16} lt 4: for_4_body
        cp   %30, #%04
        jr   ult, for_4_body
        ; const {r0}, 1
        ld   r0, #%01
        jr   canPlace_Pu8_Pu8_Pi8_Pi8_ret

if_9_then:
        ; const {r0}, 0
        ld   r0, #%00
        jr   canPlace_Pu8_Pu8_Pi8_Pi8_ret

if_5_then:
        ; const {r0}, 0
        ld   r0, #%00
canPlace_Pu8_Pu8_Pi8_Pi8_ret:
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
        ret

        ; bool visibleCell_Pi8_Pi8
        ; arg row (i8): r0
        ; arg column (i8): r1
visibleCell_Pi8_Pi8:
        ; 102:55 return row >= 0 && row < 16 && column >= 0 && column < 10
        ; 102:55 logic and
        ; 102:40 logic and
        ; 102:18 logic and
        ; gteq t.2.1{r2}, param.row{r0}, 0
        cp   r0, #%00
        jr   ge, .ge1
        ld   r2, #0  ; false
        jr   .1
.ge1:
        ld   r2, #1
.1:
        ; branch t.2.1{r2} notequals 0: and_2nd_12
        cp   r2, #%00
        jr   ne, and_2nd_12
        ; move t.2.2{r0}, t.2.1{r2}
        ld   r0, r2
        jr   and_next_12

and_2nd_12:
        ; lt t.2.3{r0}, param.row{r0}, 16
        cp   r0, #%10
        jr   lt, .lt2
        ld   r0, #0  ; false
        jr   .2
.lt2:
        ld   r0, #1
.2:
and_next_12:
        ; branch t.2.2{r0} equals 0: and_next_11
        cp   r0, #%00
        jr   eq, and_next_11
        ; gteq t.2.5{r0}, param.column{r1}, 0
        cp   r1, #%00
        jr   ge, .ge3
        ld   r0, #0  ; false
        jr   .3
.ge3:
        ld   r0, #1
.3:
and_next_11:
        ; branch t.2.4{r0} equals 0: visibleCell_Pi8_Pi8_ret
        cp   r0, #%00
        jr   eq, visibleCell_Pi8_Pi8_ret
        ; lt t.2.7{r0}, param.column{r1}, 10
        cp   r1, #%0a
        jr   lt, .lt4
        ld   r0, #0  ; false
        jr   .4
.lt4:
        ld   r0, #1
.4:
visibleCell_Pi8_Pi8_ret:
        ret

        ; i8 dropPositionY
dropPositionY:
        ; save clobbered non-volatile registers
        push r8
        ; addrof a.1.1{r0}, pieceY
        ld   r0, #hi(var_6)
        ld   r1, #lo(var_6)
        ; load y.1{r2}, [a.1.1{r0}]
        lde  r2, @rr0
        ; 107:2 while canPlace_Pu8_Pu8_Pi8_Pi8([ExprVarAccess[varName=currentPiece, index=2, scope=global, type=u8, varIsArray=false, location=107:17], ExprVarAccess[varName=currentRotation, index=4, scope=global, type=u8, varIsArray=false, location=107:31], ExprVarAccess[varName=pieceX, index=5, scope=global, type=i8, varIsArray=false, location=107:48], ExprBinary[op=+, type=i8, left=ExprVarAccess[varName=y, index=0, scope=function, type=i8, varIsArray=false, location=107:56], right=ExprIntLiteral[value=1, type=i8, location=107:60], location=107:58]])
        ; move y.2{r8}, y.1{r2}
        ld   r8, r2
        jr   while_13

while_13_body:
        ; move y.3{r0}, y.2{r8}
        ld   r0, r8
        ; add y.3{r0}, 1
        inc  r0
        ; move y.2{r8}, y.3{r0}
        ld   r8, r0
while_13:
        ; addrof a.3.1{r0}, currentPiece
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.4.1{r2}, [a.3.1{r0}]
        lde  r2, @rr0
        ; addrof a.5.1{r0}, currentRotation
        ld   r0, #hi(var_4)
        ld   r1, #lo(var_4)
        ; load t.6.1{r3}, [a.5.1{r0}]
        lde  r3, @rr0
        ; addrof a.7.1{r0}, pieceX
        ld   r0, #hi(var_5)
        ld   r1, #lo(var_5)
        ; load t.8.1{r4}, [a.7.1{r0}]
        lde  r4, @rr0
        ; move t.9.1{r5}, y.2{r8}
        ld   r5, r8
        ; add t.9.1{r5}, 1
        inc  r5
        ; move t.4.1{r0}, t.4.1{r2}
        ld   r0, r2
        ; move t.6.1{r1}, t.6.1{r3}
        ld   r1, r3
        ; move t.8.1{r2}, t.8.1{r4}
        ld   r2, r4
        ; move t.9.1{r3}, t.9.1{r5}
        ld   r3, r5
        ; call t.2.1{r0} = canPlace_Pu8_Pu8_Pi8_Pi8[t.4.1{r0}, t.6.1{r1}, t.8.1{r2}, t.9.1{r3}] -> bool
        call canPlace_Pu8_Pu8_Pi8_Pi8
        ; branch t.2.1{r0} notequals 0: while_13_body
        cp   r0, #%00
        jr   ne, while_13_body
        ; 110:9 return y
        ; move y.2{r0}, y.2{r8}
        ld   r0, r8
        ; restore clobbered non-volatile registers
        pop  r8
        ret

        ; void printCell_Pu8
        ; arg value (u8): r0
printCell_Pu8:
        ; const chr.1{r1}, 32
        ld   r1, #%20
        ; 115:2 if value != 0
        ; branch param.value{r0} notequals 0: if_14_then
        cp   r0, #%00
        jr   ne, if_14_then
        ; move chr.2{r0}, chr.1{r1}
        ld   r0, r1
        jr   if_14_end

if_14_then:
        ; add chr.3{r0}, 48
        add  r0, #%30
if_14_end:
        ; call printChar_Pu8[chr.2{r0}]
        call printChar_Pu8
        ret

        ; void clearScreenRow_Pi16
        ; arg row (i16): r0
clearScreenRow_Pi16:
        ; save clobbered non-volatile registers
        push r8
        ; const arg.0.1{r2}, 0
        ld   r2, #%00
        ld   r3, #%00
        ; call setCursor_Pi16_Pi16[param.row{r0}, arg.0.1{r2}]
        call setCursor_Pi16_Pi16
        ; const column.1{r0}, 0
        ld   r0, #%00
        ; 123:2 for column < 40
        ; move column.2{r8}, column.1{r0}
        ld   r8, r0
        jr   for_15

for_15_body:
        ; const arg.1.0{r0}, 32
        ld   r0, #%20
        ; call printChar_Pu8[arg.1.0{r0}]
        call printChar_Pu8
        ; move column.3{r0}, column.2{r8}
        ld   r0, r8
        ; add column.3{r0}, 1
        inc  r0
        ; move column.2{r8}, column.3{r0}
        ld   r8, r0
for_15:
        ; branch column.2{r8} lt 40: for_15_body
        cp   r8, #%28
        jr   ult, for_15_body
        ; restore clobbered non-volatile registers
        pop  r8
        ret

        ; void drawBoard
drawBoard:
        ; save clobbered non-volatile registers
        push r8
        push r9
        ; const row.1{r0}, 0
        ld   r0, #%00
        ; 129:2 for row < 16
        ; move row.2{r8}, row.1{r0}
        ld   r8, r0
        jr   for_16

for_16_body:
        ; move t.3.1{r0}, row.2{r8}
        ld   r0, r8
        ; add t.3.1{r0}, 3
        add  r0, #%03
        ; cast t.2.1{r0}(i16), t.3.1{r0}(u8)
        ld   r1, r0
        ld   r0, #0
        ; const arg.0.1{r2}, 14
        ld   r2, #%00
        ld   r3, #%0e
        ; call setCursor_Pi16_Pi16[t.2.1{r0}, arg.0.1{r2}]
        call setCursor_Pi16_Pi16
        ; const arg.1.0{r0}, 124
        ld   r0, #%7c
        ; call printChar_Pu8[arg.1.0{r0}]
        call printChar_Pu8
        ; const column.1{r0}, 0
        ld   r0, #%00
        ; 132:3 for column < 10
        ; move column.2{r9}, column.1{r0}
        ld   r9, r0
        jr   for_17

for_17_body:
        ; move t.8.1{r0}, row.2{r8}
        ld   r0, r8
        ; mul t.8.1{r0}, 10
        clr  %12
        ld   %13, r0
        ld   %14, #%00
        ld   %15, #%0a
        srp  #%10
        call %00BA ; mul
        srp  #%20
        ld   r0, %13
        ; add t.7.1{r0}, column.2{r9}
        add  r0, r9
        ; cast t.6.1{r0}(i16), t.7.1{r0}(u8)
        ld   r1, r0
        ld   r0, #0
        ; addrof t.5.1{r2}, board
        ld   r2, #hi(var_0)
        ld   r3, #lo(var_0)
        ; add t.5.2{r2}, t.6.1{r0}
        add  r3, r1
        adc  r2, r0
        ; load t.4.1{r0}, [t.5.2{r2}]
        lde  r0, @rr2
        ; call printCell_Pu8[t.4.1{r0}]
        call printCell_Pu8
        ; move column.3{r0}, column.2{r9}
        ld   r0, r9
        ; add column.3{r0}, 1
        inc  r0
        ; move column.2{r9}, column.3{r0}
        ld   r9, r0
for_17:
        ; branch column.2{r9} lt 10: for_17_body
        cp   r9, #%0a
        jr   ult, for_17_body
        ; const arg.3.0{r0}, 124
        ld   r0, #%7c
        ; call printChar_Pu8[arg.3.0{r0}]
        call printChar_Pu8
        ; move row.4{r0}, row.2{r8}
        ld   r0, r8
        ; add row.4{r0}, 1
        inc  r0
        ; move row.2{r8}, row.4{r0}
        ld   r8, r0
for_16:
        ; branch row.2{r8} lt 16: for_16_body
        cp   r8, #%10
        jr   ult, for_16_body
        ; const arg.4.0{r0}, 19
        ld   r0, #%00
        ld   r1, #%13
        ; const arg.4.1{r2}, 14
        ld   r2, #%00
        ld   r3, #%0e
        ; call setCursor_Pi16_Pi16[arg.4.0{r0}, arg.4.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.9.1{r0}, [string-1]
        ld   r0, #hi(string_1)
        ld   r1, #lo(string_1)
        ; call printString_P_pu8[t.9.1{r0}]
        call printString_P_pu8
        ; restore clobbered non-volatile registers
        pop  r9
        pop  r8
        ret

        ; void drawActive
drawActive:
        ; save clobbered non-volatile registers
        push r8
        push r9
        push r10
        ; 142:2 if gameOver
        ; addrof a.4.1{r0}, gameOver
        ld   r0, #hi(var_11)
        ld   r1, #lo(var_11)
        ; load t.5.1{r2}, [a.4.1{r0}]
        lde  r2, @rr0
        ; branch t.5.1{r2} notequals 0: drawActive_ret
        cp   r2, #%00
        jr   ne, drawActive_ret
        ; const index.1{r0}, 0
        ld   r0, #%00
        ; 145:2 for index < 4
        ; move index.2{r8}, index.1{r0}
        ld   r8, r0
        jr   for_19

for_19_body:
        ; addrof a.6.1{r0}, currentPiece
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.7.1{r2}, [a.6.1{r0}]
        lde  r2, @rr0
        ; addrof a.8.1{r0}, currentRotation
        ld   r0, #hi(var_4)
        ld   r1, #lo(var_4)
        ; load t.9.1{r3}, [a.8.1{r0}]
        lde  r3, @rr0
        ; move t.7.1{r0}, t.7.1{r2}
        ld   r0, r2
        ; move t.9.1{r1}, t.9.1{r3}
        ld   r1, r3
        ; move index.2{r2}, index.2{r8}
        ld   r2, r8
        ; call cell.1{r0} = shapeCell_Pu8_Pu8_Pu8[t.7.1{r0}, t.9.1{r1}, index.2{r2}] -> u8
        call shapeCell_Pu8_Pu8_Pu8
        ; addrof a.10.1{r2}, pieceY
        ld   r2, #hi(var_6)
        ld   r3, #lo(var_6)
        ; load t.11.1{r1}, [a.10.1{r2}]
        lde  r1, @rr2
        ; move t.13.1{r2}, cell.1{r0}
        ld   r2, r0
        ; shiftright t.13.1{r2}, 2
        rcf
        rrc  r2
        rcf
        rrc  r2
        ; cast t.12.1{r2}(i8), t.13.1{r2}(u8)
        ; move row.1{r9}, t.11.1{r1}
        ld   r9, r1
        ; add row.1{r9}, t.12.1{r2}
        add  r9, r2
        ; addrof a.14.1{r2}, pieceX
        ld   r2, #hi(var_5)
        ld   r3, #lo(var_5)
        ; load t.15.1{r1}, [a.14.1{r2}]
        lde  r1, @rr2
        ; and t.17.1{r0}, 3
        and  r0, #%03
        ; cast t.16.1{r0}(i8), t.17.1{r0}(u8)
        ; move column.1{r10}, t.15.1{r1}
        ld   r10, r1
        ; add column.1{r10}, t.16.1{r0}
        add  r10, r0
        ; 149:3 if visibleCell_Pi8_Pi8([ExprVarAccess[varName=row, index=2, scope=function, type=i8, varIsArray=false, location=149:18], ExprVarAccess[varName=column, index=3, scope=function, type=i8, varIsArray=false, location=149:23]])
        ; move row.1{r0}, row.1{r9}
        ld   r0, r9
        ; move column.1{r1}, column.1{r10}
        ld   r1, r10
        ; call t.18.1{r0} = visibleCell_Pi8_Pi8[row.1{r0}, column.1{r1}] -> bool
        call visibleCell_Pi8_Pi8
        ; branch t.18.1{r0} equals 0: for_19_continue
        cp   r0, #%00
        jr   eq, for_19_continue
        ; move t.20.1{r0}, row.1{r9}
        ld   r0, r9
        ; add t.20.1{r0}, 3
        add  r0, #%03
        ; cast t.19.1{r0}(i16), t.20.1{r0}(i8)
        ld   r1, r0
        ld   r0, r1
        rl   r0
        sbc  r0, r0
        ; move t.23.1{r2}, column.1{r10}
        ld   r2, r10
        ; add t.23.1{r2}, 14
        add  r2, #%0e
        ; add t.22.1{r2}, 1
        inc  r2
        ; cast t.21.1{r2}(i16), t.22.1{r2}(i8)
        ld   r3, r2
        ld   r2, r3
        rl   r2
        sbc  r2, r2
        ; call setCursor_Pi16_Pi16[t.19.1{r0}, t.21.1{r2}]
        call setCursor_Pi16_Pi16
        ; addrof a.25.1{r0}, currentPiece
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.26.1{r2}, [a.25.1{r0}]
        lde  r2, @rr0
        ; move t.24.1{r0}, t.26.1{r2}
        ld   r0, r2
        ; add t.24.1{r0}, 1
        inc  r0
        ; call printCell_Pu8[t.24.1{r0}]
        call printCell_Pu8
for_19_continue:
        ; move index.4{r0}, index.2{r8}
        ld   r0, r8
        ; add index.4{r0}, 1
        inc  r0
        ; move index.2{r8}, index.4{r0}
        ld   r8, r0
for_19:
        ; branch index.2{r8} lt 4: for_19_body, drawActive_ret
        cp   r8, #%04
        jr   ult, for_19_body
drawActive_ret:
        ; restore clobbered non-volatile registers
        pop  r10
        pop  r9
        pop  r8
        ret

        ; void drawNext
drawNext:
        ; save clobbered non-volatile registers
        push r8
        ; const arg.0.0{r0}, 2
        ld   r0, #%00
        ld   r1, #%02
        ; const arg.0.1{r2}, 28
        ld   r2, #%00
        ld   r3, #%1c
        ; call setCursor_Pi16_Pi16[arg.0.0{r0}, arg.0.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.5.1{r0}, [string-2]
        ld   r0, #hi(string_2)
        ld   r1, #lo(string_2)
        ; call printString_P_pu8[t.5.1{r0}]
        call printString_P_pu8
        ; const row.1{r0}, 0
        ld   r0, #%00
        ; 159:2 for row < 4
        ; move row.2{r8}, row.1{r0}
        ld   r8, r0
        jr   for_21

for_21_body:
        ; move t.7.1{r0}, row.2{r8}
        ld   r0, r8
        ; add t.7.1{r0}, 3
        add  r0, #%03
        ; cast t.6.1{r0}(i16), t.7.1{r0}(u8)
        ld   r1, r0
        ld   r0, #0
        ; const arg.2.1{r2}, 28
        ld   r2, #%00
        ld   r3, #%1c
        ; call setCursor_Pi16_Pi16[t.6.1{r0}, arg.2.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.8.1{r0}, [string-3]
        ld   r0, #hi(string_3)
        ld   r1, #lo(string_3)
        ; call printString_P_pu8[t.8.1{r0}]
        call printString_P_pu8
        ; move row.3{r0}, row.2{r8}
        ld   r0, r8
        ; add row.3{r0}, 1
        inc  r0
        ; move row.2{r8}, row.3{r0}
        ld   r8, r0
for_21:
        ; branch row.2{r8} lt 4: for_21_body
        cp   r8, #%04
        jr   ult, for_21_body
        ; const index.1{r0}, 0
        ld   r0, #%00
        ; 163:2 for index < 4
        ; move index.2{r8}, index.1{r0}
        ld   r8, r0
        jr   for_22

for_22_body:
        ; addrof a.9.1{r0}, nextPiece
        ld   r0, #hi(var_3)
        ld   r1, #lo(var_3)
        ; load t.10.1{r2}, [a.9.1{r0}]
        lde  r2, @rr0
        ; move t.10.1{r0}, t.10.1{r2}
        ld   r0, r2
        ; move index.2{r2}, index.2{r8}
        ld   r2, r8
        ; const arg.4.1{r1}, 0
        ld   r1, #%00
        ; call cell.1{r0} = shapeCell_Pu8_Pu8_Pu8[t.10.1{r0}, arg.4.1{r1}, index.2{r2}] -> u8
        call shapeCell_Pu8_Pu8_Pu8
        ; move t.12.1{r1}, cell.1{r0}
        ld   r1, r0
        ; shiftright t.12.1{r1}, 2
        rcf
        rrc  r1
        rcf
        rrc  r1
        ; cast t.11.1{r1}(i8), t.12.1{r1}(u8)
        ; add row.4{r1}, 3
        add  r1, #%03
        ; and t.14.1{r0}, 3
        and  r0, #%03
        ; cast t.13.1{r0}(i8), t.14.1{r0}(u8)
        ; add column.1{r0}, 28
        add  r0, #%1c
        ; cast t.15.1{r1}(i16), row.4{r1}(i8)
        ld   r2, r1
        ld   r1, r2
        rl   r1
        sbc  r1, r1
        ; cast t.16.1{r3}(i16), column.1{r0}(i8)
        ld   r4, r0
        ld   r3, r4
        rl   r3
        sbc  r3, r3
        ; move t.15.1{r0}, t.15.1{r1}
        ld   r0, r1
        ld   r1, r2
        ; move t.16.1{r2}, t.16.1{r3}
        ld   r2, r3
        ld   r3, r4
        ; call setCursor_Pi16_Pi16[t.15.1{r0}, t.16.1{r2}]
        call setCursor_Pi16_Pi16
        ; addrof a.18.1{r0}, nextPiece
        ld   r0, #hi(var_3)
        ld   r1, #lo(var_3)
        ; load t.19.1{r2}, [a.18.1{r0}]
        lde  r2, @rr0
        ; move t.17.1{r0}, t.19.1{r2}
        ld   r0, r2
        ; add t.17.1{r0}, 1
        inc  r0
        ; call printCell_Pu8[t.17.1{r0}]
        call printCell_Pu8
        ; move index.3{r0}, index.2{r8}
        ld   r0, r8
        ; add index.3{r0}, 1
        inc  r0
        ; move index.2{r8}, index.3{r0}
        ld   r8, r0
for_22:
        ; branch index.2{r8} lt 4: for_22_body
        cp   r8, #%04
        jr   ult, for_22_body
        ; restore clobbered non-volatile registers
        pop  r8
        ret

        ; u8 decimalDigits_Pi16
        ; arg value (i16): r0
decimalDigits_Pi16:
        ; const digits.1{r2}, 1
        ld   r2, #%01
        ; 174:2 while value >= 10
        jr   while_23

while_23_body:
        ; div value.2{r0}, 10
        ld   %12, r0
        ld   %13, r1
        ld   %14, #%00
        ld   %15, #%0a
        srp  #%10
        call %00E0 ; div
        srp  #%20
        ld   r0, %12
        ld   r1, %13
        ; add digits.3{r2}, 1
        inc  r2
while_23:
        ; branch value.1{r0} gteq 10: while_23_body
        cp   r0, #%00
        jr   gt, while_23_body
        jr   ne, .gt5
        cp   r1, #%0a
        jr   uge, while_23_body
.gt5:
        ; 178:9 return digits
        ; move digits.2{r0}, digits.2{r2}
        ld   r0, r2
        ret

        ; void redraw
redraw:
        ; call drawBoard[]
        call drawBoard
        ; call drawActive[]
        call drawActive
        ret

        ; void rememberDrawnActive
rememberDrawnActive:
        ; addrof a.1.1{r0}, pieceX
        ld   r0, #hi(var_5)
        ld   r1, #lo(var_5)
        ; load t.0.1{r2}, [a.1.1{r0}]
        lde  r2, @rr0
        ; addrof a.2.1{r0}, drawnX
        ld   r0, #hi(var_13)
        ld   r1, #lo(var_13)
        ; store [a.2.1{r0}], t.0.1{r2}
        lde  @rr0, r2
        ; addrof a.4.1{r0}, pieceY
        ld   r0, #hi(var_6)
        ld   r1, #lo(var_6)
        ; load t.3.1{r2}, [a.4.1{r0}]
        lde  r2, @rr0
        ; addrof a.5.1{r0}, drawnY
        ld   r0, #hi(var_14)
        ld   r1, #lo(var_14)
        ; store [a.5.1{r0}], t.3.1{r2}
        lde  @rr0, r2
        ; addrof a.7.1{r0}, currentRotation
        ld   r0, #hi(var_4)
        ld   r1, #lo(var_4)
        ; load t.6.1{r2}, [a.7.1{r0}]
        lde  r2, @rr0
        ; addrof a.8.1{r0}, drawnRotation
        ld   r0, #hi(var_15)
        ld   r1, #lo(var_15)
        ; store [a.8.1{r0}], t.6.1{r2}
        lde  @rr0, r2
        ; addrof a.10.1{r0}, currentPiece
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.9.1{r2}, [a.10.1{r0}]
        lde  r2, @rr0
        ; addrof a.11.1{r0}, drawnPiece
        ld   r0, #hi(var_16)
        ld   r1, #lo(var_16)
        ; store [a.11.1{r0}], t.9.1{r2}
        lde  @rr0, r2
        ; const t.12.1{r0}, 1
        ld   r0, #%01
        ; addrof a.13.1{r2}, drawnValid
        ld   r2, #hi(var_17)
        ld   r3, #lo(var_17)
        ; store [a.13.1{r2}], t.12.1{r0}
        lde  @rr2, r0
        ret

        ; void redrawActive
redrawActive:
        ; save clobbered non-volatile registers
        push r8
        push r9
        push r10
        ; 195:2 if !drawnValid || boardDirty
        ; addrof a.4.1{r0}, drawnValid
        ld   r0, #hi(var_17)
        ld   r1, #lo(var_17)
        ; load t.5.1{r2}, [a.4.1{r0}]
        lde  r2, @rr0
        ; branch t.5.1{r2} equals 0: if_24_then
        cp   r2, #%00
        jr   eq, if_24_then
        ; addrof a.6.1{r0}, boardDirty
        ld   r0, #hi(var_18)
        ld   r1, #lo(var_18)
        ; load t.7.1{r2}, [a.6.1{r0}]
        lde  r2, @rr0
        ; branch t.7.1{r2} notequals 0: if_24_then
        cp   r2, #%00
        jr   ne, if_24_then
        ; const index.1{r0}, 0
        ld   r0, #%00
        ; 201:3 for index < 4
        ; move index.2{r8}, index.1{r0}
        ld   r8, r0
        jr   for_26

for_26_body:
        ; addrof a.10.1{r0}, drawnPiece
        ld   r0, #hi(var_16)
        ld   r1, #lo(var_16)
        ; load t.11.1{r2}, [a.10.1{r0}]
        lde  r2, @rr0
        ; addrof a.12.1{r0}, drawnRotation
        ld   r0, #hi(var_15)
        ld   r1, #lo(var_15)
        ; load t.13.1{r3}, [a.12.1{r0}]
        lde  r3, @rr0
        ; move t.11.1{r0}, t.11.1{r2}
        ld   r0, r2
        ; move t.13.1{r1}, t.13.1{r3}
        ld   r1, r3
        ; move index.2{r2}, index.2{r8}
        ld   r2, r8
        ; call cell.1{r0} = shapeCell_Pu8_Pu8_Pu8[t.11.1{r0}, t.13.1{r1}, index.2{r2}] -> u8
        call shapeCell_Pu8_Pu8_Pu8
        ; addrof a.14.1{r2}, drawnY
        ld   r2, #hi(var_14)
        ld   r3, #lo(var_14)
        ; load t.15.1{r1}, [a.14.1{r2}]
        lde  r1, @rr2
        ; move t.17.1{r2}, cell.1{r0}
        ld   r2, r0
        ; shiftright t.17.1{r2}, 2
        rcf
        rrc  r2
        rcf
        rrc  r2
        ; cast t.16.1{r2}(i8), t.17.1{r2}(u8)
        ; move row.1{r9}, t.15.1{r1}
        ld   r9, r1
        ; add row.1{r9}, t.16.1{r2}
        add  r9, r2
        ; addrof a.18.1{r2}, drawnX
        ld   r2, #hi(var_13)
        ld   r3, #lo(var_13)
        ; load t.19.1{r1}, [a.18.1{r2}]
        lde  r1, @rr2
        ; and t.21.1{r0}, 3
        and  r0, #%03
        ; cast t.20.1{r0}(i8), t.21.1{r0}(u8)
        ; move column.1{r10}, t.19.1{r1}
        ld   r10, r1
        ; add column.1{r10}, t.20.1{r0}
        add  r10, r0
        ; 205:4 if visibleCell_Pi8_Pi8([ExprVarAccess[varName=row, index=2, scope=function, type=i8, varIsArray=false, location=205:19], ExprVarAccess[varName=column, index=3, scope=function, type=i8, varIsArray=false, location=205:24]])
        ; move row.1{r0}, row.1{r9}
        ld   r0, r9
        ; move column.1{r1}, column.1{r10}
        ld   r1, r10
        ; call t.22.1{r0} = visibleCell_Pi8_Pi8[row.1{r0}, column.1{r1}] -> bool
        call visibleCell_Pi8_Pi8
        ; branch t.22.1{r0} equals 0: for_26_continue
        cp   r0, #%00
        jr   eq, for_26_continue
        ; move t.24.1{r0}, row.1{r9}
        ld   r0, r9
        ; add t.24.1{r0}, 3
        add  r0, #%03
        ; cast t.23.1{r0}(i16), t.24.1{r0}(i8)
        ld   r1, r0
        ld   r0, r1
        rl   r0
        sbc  r0, r0
        ; move t.27.1{r2}, column.1{r10}
        ld   r2, r10
        ; add t.27.1{r2}, 14
        add  r2, #%0e
        ; add t.26.1{r2}, 1
        inc  r2
        ; cast t.25.1{r2}(i16), t.26.1{r2}(i8)
        ld   r3, r2
        ld   r2, r3
        rl   r2
        sbc  r2, r2
        ; call setCursor_Pi16_Pi16[t.23.1{r0}, t.25.1{r2}]
        call setCursor_Pi16_Pi16
        ; cast t.33.1{r0}(u8), row.1{r9}(i8)
        ld   r0, r9
        ; mul t.32.1{r0}, 10
        clr  %12
        ld   %13, r0
        ld   %14, #%00
        ld   %15, #%0a
        srp  #%10
        call %00BA ; mul
        srp  #%20
        ld   r0, %13
        ; cast t.34.1{r1}(u8), column.1{r10}(i8)
        ld   r1, r10
        ; add t.31.1{r0}, t.34.1{r1}
        add  r0, r1
        ; cast t.30.1{r0}(i16), t.31.1{r0}(u8)
        ld   r1, r0
        ld   r0, #0
        ; addrof t.29.1{r2}, board
        ld   r2, #hi(var_0)
        ld   r3, #lo(var_0)
        ; add t.29.2{r2}, t.30.1{r0}
        add  r3, r1
        adc  r2, r0
        ; load t.28.1{r0}, [t.29.2{r2}]
        lde  r0, @rr2
        ; call printCell_Pu8[t.28.1{r0}]
        call printCell_Pu8
for_26_continue:
        ; move index.4{r0}, index.2{r8}
        ld   r0, r8
        ; add index.4{r0}, 1
        inc  r0
        ; move index.2{r8}, index.4{r0}
        ld   r8, r0
for_26:
        ; branch index.2{r8} lt 4: for_26_body
        cp   r8, #%04
        jr   ult, for_26_body
        ; call drawActive[]
        call drawActive
        jr   if_24_end

if_24_then:
        ; call redraw[]
        call redraw
        ; const t.8.1{r0}, 0
        ld   r0, #%00
        ; addrof a.9.1{r2}, boardDirty
        ld   r2, #hi(var_18)
        ld   r3, #lo(var_18)
        ; store [a.9.1{r2}], t.8.1{r0}
        lde  @rr2, r0
if_24_end:
        ; call rememberDrawnActive[]
        call rememberDrawnActive
        ; restore clobbered non-volatile registers
        pop  r10
        pop  r9
        pop  r8
        ret

        ; void drawRightAligned_Pi16_P_pu8_Pu8_Pi16
        ; arg row (i16): r0
        ; arg label (u8*): r2
        ; arg labelLength (u8): r4
        ; arg value (i16): r5
drawRightAligned_Pi16_P_pu8_Pu8_Pi16:
        ; save clobbered non-volatile registers
        push r8
        push r9
        push r10
        push r11
        push r12
        push r13
        push r14
        ; move param.row{r8}, row{r0}
        ld   r9, r1
        ld   r8, r0
        ; move param.label{r10}, label{r2}
        ld   r11, r3
        ld   r10, r2
        ; move param.labelLength{r12}, labelLength{r4}
        ld   r12, r4
        ; move param.value{r13}, value{r5}
        ld   r14, r6
        ld   r13, r5
        ; move param.value{r0}, param.value{r13}
        ld   r0, r13
        ld   r1, r14
        ; call t.5.1{r0} = decimalDigits_Pi16[param.value{r0}] -> u8
        call decimalDigits_Pi16
        ; move length.1{r1}, param.labelLength{r12}
        ld   r1, r12
        ; add length.1{r1}, t.5.1{r0}
        add  r1, r0
        ; const t.8.1{r0}, 40
        ld   r0, #%28
        ; sub t.7.1{r0}, length.1{r1}
        sub  r0, r1
        ; cast t.6.1{r2}(i16), t.7.1{r0}(u8)
        ld   r3, r0
        ld   r2, #0
        ; move param.row{r0}, param.row{r8}
        ld   r0, r8
        ld   r1, r9
        ; call setCursor_Pi16_Pi16[param.row{r0}, t.6.1{r2}]
        call setCursor_Pi16_Pi16
        ; move param.label{r0}, param.label{r10}
        ld   r0, r10
        ld   r1, r11
        ; call printString_P_pu8[param.label{r0}]
        call printString_P_pu8
        ; move param.value{r0}, param.value{r13}
        ld   r0, r13
        ld   r1, r14
        ; call printUint_Pi16[param.value{r0}]
        call printUint_Pi16
        ; restore clobbered non-volatile registers
        pop  r14
        pop  r13
        pop  r12
        pop  r11
        pop  r10
        pop  r9
        pop  r8
        ret

        ; void drawScore
drawScore:
        ; save clobbered non-volatile registers
        push r8
        push r9
        ; const arg.0.0{r0}, 0
        ld   r0, #%00
        ld   r1, #%00
        ; const arg.0.1{r2}, 14
        ld   r2, #%00
        ld   r3, #%0e
        ; call setCursor_Pi16_Pi16[arg.0.0{r0}, arg.0.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.2.1{r0}, [string-4]
        ld   r0, #hi(string_4)
        ld   r1, #lo(string_4)
        ; call printString_P_pu8[t.2.1{r0}]
        call printString_P_pu8
        ; const row.1{r0}, 0
        ld   r0, #%00
        ; 225:2 for row < 2
        ; move row.2{r8}, row.1{r0}
        ld   r8, r0
        jr   for_28

for_28_body:
        ; const column.1{r0}, 20
        ld   r0, #%14
        ; 226:3 for column < 40
        ; move column.2{r9}, column.1{r0}
        ld   r9, r0
        jr   for_29

for_29_body:
        ; cast t.3.1{r0}(i16), row.2{r8}(u8)
        ld   r1, r8
        ld   r0, #0
        ; cast t.4.1{r2}(i16), column.2{r9}(u8)
        ld   r3, r9
        ld   r2, #0
        ; call setCursor_Pi16_Pi16[t.3.1{r0}, t.4.1{r2}]
        call setCursor_Pi16_Pi16
        ; const arg.3.0{r0}, 32
        ld   r0, #%20
        ; call printChar_Pu8[arg.3.0{r0}]
        call printChar_Pu8
        ; move column.3{r0}, column.2{r9}
        ld   r0, r9
        ; add column.3{r0}, 1
        inc  r0
        ; move column.2{r9}, column.3{r0}
        ld   r9, r0
for_29:
        ; branch column.2{r9} lt 40: for_29_body
        cp   r9, #%28
        jr   ult, for_29_body
        ; move row.4{r0}, row.2{r8}
        ld   r0, r8
        ; add row.4{r0}, 1
        inc  r0
        ; move row.2{r8}, row.4{r0}
        ld   r8, r0
for_28:
        ; branch row.2{r8} lt 2: for_28_body
        cp   r8, #%02
        jr   ult, for_28_body
        ; const t.5.1{r2}, [string-5]
        ld   r2, #hi(string_5)
        ld   r3, #lo(string_5)
        ; addrof a.6.1{r0}, score
        ld   r0, #hi(var_7)
        ld   r1, #lo(var_7)
        ; load t.7.1{r5}, [a.6.1{r0}]
        lde  r5, @rr0
        incw r0
        lde  r6, @rr0
        decw r0
        ; const arg.4.0{r0}, 0
        ld   r0, #%00
        ld   r1, #%00
        ; const arg.4.2{r4}, 7
        ld   r4, #%07
        ; call drawRightAligned_Pi16_P_pu8_Pu8_Pi16[arg.4.0{r0}, t.5.1{r2}, arg.4.2{r4}, t.7.1{r5}]
        call drawRightAligned_Pi16_P_pu8_Pu8_Pi16
        ; const t.8.1{r2}, [string-6]
        ld   r2, #hi(string_6)
        ld   r3, #lo(string_6)
        ; addrof a.9.1{r0}, highscore
        ld   r0, #hi(var_8)
        ld   r1, #lo(var_8)
        ; load t.10.1{r5}, [a.9.1{r0}]
        lde  r5, @rr0
        incw r0
        lde  r6, @rr0
        decw r0
        ; const arg.5.0{r0}, 1
        ld   r0, #%00
        ld   r1, #%01
        ; const arg.5.2{r4}, 11
        ld   r4, #%0b
        ; call drawRightAligned_Pi16_P_pu8_Pu8_Pi16[arg.5.0{r0}, t.8.1{r2}, arg.5.2{r4}, t.10.1{r5}]
        call drawRightAligned_Pi16_P_pu8_Pu8_Pi16
        ; const t.11.1{r0}, 0
        ld   r0, #%00
        ; addrof a.12.1{r2}, scoreDirty
        ld   r2, #hi(var_19)
        ld   r3, #lo(var_19)
        ; store [a.12.1{r2}], t.11.1{r0}
        lde  @rr2, r0
        ; restore clobbered non-volatile registers
        pop  r9
        pop  r8
        ret

        ; void drawStatus
drawStatus:
        ; const arg.0.0{r0}, 20
        ld   r0, #%00
        ld   r1, #%14
        ; call clearScreenRow_Pi16[arg.0.0{r0}]
        call clearScreenRow_Pi16
        ; const arg.1.0{r0}, 20
        ld   r0, #%00
        ld   r1, #%14
        ; const arg.1.1{r2}, 0
        ld   r2, #%00
        ld   r3, #%00
        ; call setCursor_Pi16_Pi16[arg.1.0{r0}, arg.1.1{r2}]
        call setCursor_Pi16_Pi16
        ; 239:2 if gameOver
        ; addrof a.0.1{r0}, gameOver
        ld   r0, #hi(var_11)
        ld   r1, #lo(var_11)
        ; load t.1.1{r2}, [a.0.1{r0}]
        lde  r2, @rr0
        ; branch t.1.1{r2} notequals 0: if_30_then
        cp   r2, #%00
        jr   ne, if_30_then
        ; 242:7 if paused
        ; addrof a.3.1{r0}, paused
        ld   r0, #hi(var_12)
        ld   r1, #lo(var_12)
        ; load t.4.1{r2}, [a.3.1{r0}]
        lde  r2, @rr0
        ; branch t.4.1{r2} equals 0: if_31_else, if_31_then
        cp   r2, #%00
        jr   eq, if_31_else
        jr   if_31_then

if_30_then:
        ; const t.2.1{r0}, [string-7]
        ld   r0, #hi(string_7)
        ld   r1, #lo(string_7)
        ; call printString_P_pu8[t.2.1{r0}]
        call printString_P_pu8
        jr   if_30_end

if_31_else:
        ; const t.6.1{r0}, [string-9]
        ld   r0, #hi(string_9)
        ld   r1, #lo(string_9)
        ; call printString_P_pu8[t.6.1{r0}]
        call printString_P_pu8
        ; addrof a.7.1{r0}, level
        ld   r0, #hi(var_9)
        ld   r1, #lo(var_9)
        ; load t.8.1{r2}, [a.7.1{r0}]
        lde  r2, @rr0
        incw r0
        lde  r3, @rr0
        decw r0
        ; move t.8.1{r0}, t.8.1{r2}
        ld   r0, r2
        ld   r1, r3
        ; call printUint_Pi16[t.8.1{r0}]
        call printUint_Pi16
        jr   if_30_end

if_31_then:
        ; const t.5.1{r0}, [string-8]
        ld   r0, #hi(string_8)
        ld   r1, #lo(string_8)
        ; call printString_P_pu8[t.5.1{r0}]
        call printString_P_pu8
if_30_end:
        ; const t.9.1{r0}, 0
        ld   r0, #%00
        ; addrof a.10.1{r2}, statusDirty
        ld   r2, #hi(var_20)
        ld   r3, #lo(var_20)
        ; store [a.10.1{r2}], t.9.1{r0}
        lde  @rr2, r0
        ret

        ; u8 clearLines
clearLines:
        ; save clobbered non-volatile registers
        push r8
        push r9
        ; const cleared.1{r0}, 0
        ld   r0, #%00
        ; const width.1{r1}, 10
        ld   r1, #%0a
        ; const row.1{r2}, 15
        ld   r2, #%0f
        ; 256:2 while row >= 0
        jr   while_32

while_32_body:
        ; const full.1{r3}, 1
        ld   r3, #%01
        ; const column.1{r4}, 0
        ld   r4, #%00
        ; 258:3 for column < width
        jr   for_33

for_33_body:
        ; 259:4 if [...] == 0
        ; cast t.13.1{r5}(u8), row.2{r2}(i8)
        ld   r5, r2
        ; mul t.12.1{r5}, 10
        clr  %12
        ld   %13, r5
        ld   %14, #%00
        ld   %15, #%0a
        srp  #%10
        call %00BA ; mul
        srp  #%20
        ld   r5, %13
        ; cast t.14.1{r6}(u8), column.2{r4}(i8)
        ld   r6, r4
        ; add t.11.1{r5}, t.14.1{r6}
        add  r5, r6
        ; cast t.10.1{r5}(i16), t.11.1{r5}(u8)
        ld   r6, r5
        ld   r5, #0
        ; addrof t.9.1{r8}, board
        ld   r8, #hi(var_0)
        ld   r9, #lo(var_0)
        ; add t.9.2{r8}, t.10.1{r5}
        add  r9, r6
        adc  r8, r5
        ; load t.8.1{r5}, [t.9.2{r8}]
        lde  r5, @rr8
        ; branch t.8.1{r5} equals 0: if_34_then
        cp   r5, #%00
        jr   eq, if_34_then
        ; add column.3{r4}, 1
        inc  r4
for_33:
        ; branch column.2{r4} gteq width.1{r1}: for_33_break, for_33_body
        cp   r4, r1
        jr   ge, for_33_break
        jr   for_33_body

if_34_then:
        ; const full.4{r3}, 0
        ld   r3, #%00
for_33_break:
        ; branch full.3{r3} equals 0: if_35_end
        cp   r3, #%00
        jr   eq, if_35_end
        ; move target.1{r3}, row.2{r2}
        ld   r3, r2
        ; 266:4 while target > 0
        jr   while_36

while_36_body:
        ; const column.6{r4}, 0
        ld   r4, #%00
        ; 267:5 for column < width
        jr   for_37

for_37_body:
        ; move t.21.1{r5}, target.2{r3}
        ld   r5, r3
        ; sub t.21.1{r5}, 1
        dec  r5
        ; cast t.20.1{r5}(u8), t.21.1{r5}(i8)
        ; mul t.19.1{r5}, 10
        clr  %12
        ld   %13, r5
        ld   %14, #%00
        ld   %15, #%0a
        srp  #%10
        call %00BA ; mul
        srp  #%20
        ld   r5, %13
        ; cast t.22.1{r6}(u8), column.7{r4}(i8)
        ld   r6, r4
        ; add t.18.1{r5}, t.22.1{r6}
        add  r5, r6
        ; cast t.17.1{r5}(i16), t.18.1{r5}(u8)
        ld   r6, r5
        ld   r5, #0
        ; addrof t.16.1{r8}, board
        ld   r8, #hi(var_0)
        ld   r9, #lo(var_0)
        ; add t.16.2{r8}, t.17.1{r5}
        add  r9, r6
        adc  r8, r5
        ; load t.15.1{r5}, [t.16.2{r8}]
        lde  r5, @rr8
        ; cast t.27.1{r6}(u8), target.2{r3}(i8)
        ld   r6, r3
        ; mul t.26.1{r6}, 10
        clr  %12
        ld   %13, r6
        ld   %14, #%00
        ld   %15, #%0a
        srp  #%10
        call %00BA ; mul
        srp  #%20
        ld   r6, %13
        ; cast t.28.1{r7}(u8), column.7{r4}(i8)
        ld   r7, r4
        ; add t.25.1{r6}, t.28.1{r7}
        add  r6, r7
        ; cast t.24.1{r6}(i16), t.25.1{r6}(u8)
        ld   r7, r6
        ld   r6, #0
        ; addrof t.23.1{r8}, board
        ld   r8, #hi(var_0)
        ld   r9, #lo(var_0)
        ; add t.23.2{r8}, t.24.1{r6}
        add  r9, r7
        adc  r8, r6
        ; store [t.23.2{r8}], t.15.1{r5}
        lde  @rr8, r5
        ; add column.9{r4}, 1
        inc  r4
for_37:
        ; branch column.7{r4} lt width.1{r1}: for_37_body
        cp   r4, r1
        jr   lt, for_37_body
        ; sub target.4{r3}, 1
        dec  r3
while_36:
        ; branch target.2{r3} gt 0: while_36_body
        cp   r3, #%00
        jr   gt, while_36_body
        ; const column.4{r3}, 0
        ld   r3, #%00
        ; 272:4 for column < width
        jr   for_38

for_38_body:
        ; const t.29.1{r4}, 0
        ld   r4, #%00
        ; cast t.32.1{r5}(u8), column.5{r3}(i8)
        ld   r5, r3
        ; cast t.31.1{r5}(i16), t.32.1{r5}(u8)
        ld   r6, r5
        ld   r5, #0
        ; addrof t.30.1{r8}, board
        ld   r8, #hi(var_0)
        ld   r9, #lo(var_0)
        ; add t.30.2{r8}, t.31.1{r5}
        add  r9, r6
        adc  r8, r5
        ; store [t.30.2{r8}], t.29.1{r4}
        lde  @rr8, r4
        ; add column.8{r3}, 1
        inc  r3
for_38:
        ; branch column.5{r3} lt width.1{r1}: for_38_body
        cp   r3, r1
        jr   lt, for_38_body
        ; add cleared.9{r0}, 1
        inc  r0
        ; add row.10{r2}, 1
        inc  r2
if_35_end:
        ; sub row.7{r2}, 1
        dec  r2
while_32:
        ; branch row.2{r2} gteq 0: while_32_body
        cp   r2, #%00
        jr   ge, while_32_body
        ; 281:9 return cleared
        ; restore clobbered non-volatile registers
        pop  r9
        pop  r8
        ret

        ; u8 randomPiece
randomPiece:
        ; 285:48 return (u8)
        ; call t.2.1{r0} = random16[] -> i16
        call random16
        ; mod t.1.1{r0}, 7
        ld   %12, r0
        ld   %13, r1
        ld   %14, #%00
        ld   %15, #%07
        srp  #%10
        call %011F ; mod
        srp  #%20
        ld   r0, %12
        ld   r1, %13
        ; cast t.0.1{r0}(u8), t.1.1{r0}(i16)
        ld   r0, r1
        ret

        ; void spawnPiece
spawnPiece:
        ; addrof a.1.1{r0}, nextPiece
        ld   r0, #hi(var_3)
        ld   r1, #lo(var_3)
        ; load t.0.1{r2}, [a.1.1{r0}]
        lde  r2, @rr0
        ; addrof a.2.1{r0}, currentPiece
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; store [a.2.1{r0}], t.0.1{r2}
        lde  @rr0, r2
        ; call t.3.1{r0} = randomPiece[] -> u8
        call randomPiece
        ; addrof a.4.1{r2}, nextPiece
        ld   r2, #hi(var_3)
        ld   r3, #lo(var_3)
        ; store [a.4.1{r2}], t.3.1{r0}
        lde  @rr2, r0
        ; const t.5.1{r0}, 0
        ld   r0, #%00
        ; addrof a.6.1{r2}, currentRotation
        ld   r2, #hi(var_4)
        ld   r3, #lo(var_4)
        ; store [a.6.1{r2}], t.5.1{r0}
        lde  @rr2, r0
        ; const t.7.1{r0}, 3
        ld   r0, #%03
        ; addrof a.8.1{r2}, pieceX
        ld   r2, #hi(var_5)
        ld   r3, #lo(var_5)
        ; store [a.8.1{r2}], t.7.1{r0}
        lde  @rr2, r0
        ; const t.9.1{r0}, 0
        ld   r0, #%00
        ; addrof a.10.1{r2}, pieceY
        ld   r2, #hi(var_6)
        ld   r3, #lo(var_6)
        ; store [a.10.1{r2}], t.9.1{r0}
        lde  @rr2, r0
        ; 294:2 if !canPlace_Pu8_Pu8_Pi8_Pi8([ExprVarAccess[varName=currentPiece, index=2, scope=global, type=u8, varIsArray=false, location=294:15], ExprVarAccess[varName=currentRotation, index=4, scope=global, type=u8, varIsArray=false, location=294:29], ExprVarAccess[varName=pieceX, index=5, scope=global, type=i8, varIsArray=false, location=294:46], ExprVarAccess[varName=pieceY, index=6, scope=global, type=i8, varIsArray=false, location=294:54]])
        ; addrof a.12.1{r0}, currentPiece
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.13.1{r2}, [a.12.1{r0}]
        lde  r2, @rr0
        ; addrof a.14.1{r0}, currentRotation
        ld   r0, #hi(var_4)
        ld   r1, #lo(var_4)
        ; load t.15.1{r3}, [a.14.1{r0}]
        lde  r3, @rr0
        ; addrof a.16.1{r0}, pieceX
        ld   r0, #hi(var_5)
        ld   r1, #lo(var_5)
        ; load t.17.1{r4}, [a.16.1{r0}]
        lde  r4, @rr0
        ; addrof a.18.1{r0}, pieceY
        ld   r0, #hi(var_6)
        ld   r1, #lo(var_6)
        ; load t.19.1{r5}, [a.18.1{r0}]
        lde  r5, @rr0
        ; move t.13.1{r0}, t.13.1{r2}
        ld   r0, r2
        ; move t.15.1{r1}, t.15.1{r3}
        ld   r1, r3
        ; move t.17.1{r2}, t.17.1{r4}
        ld   r2, r4
        ; move t.19.1{r3}, t.19.1{r5}
        ld   r3, r5
        ; call t.11.1{r0} = canPlace_Pu8_Pu8_Pi8_Pi8[t.13.1{r0}, t.15.1{r1}, t.17.1{r2}, t.19.1{r3}] -> bool
        call canPlace_Pu8_Pu8_Pi8_Pi8
        ; branch t.11.1{r0} notequals 0: if_39_end
        cp   r0, #%00
        jr   ne, if_39_end
        ; const t.20.1{r0}, 1
        ld   r0, #%01
        ; addrof a.21.1{r2}, gameOver
        ld   r2, #hi(var_11)
        ld   r3, #lo(var_11)
        ; store [a.21.1{r2}], t.20.1{r0}
        lde  @rr2, r0
        ; addrof a.23.1{r2}, statusDirty
        ld   r2, #hi(var_20)
        ld   r3, #lo(var_20)
        ; store [a.23.1{r2}], t.22.1{r0}
        lde  @rr2, r0
if_39_end:
        ; call drawNext[]
        call drawNext
        ret

        ; void lockActive
lockActive:
        ; save clobbered non-volatile registers
        push r8
        push r9
        push r10
        ; const t.6.1{r0}, 1
        ld   r0, #%01
        ; addrof a.7.1{r2}, boardDirty
        ld   r2, #hi(var_18)
        ld   r3, #lo(var_18)
        ; store [a.7.1{r2}], t.6.1{r0}
        lde  @rr2, r0
        ; addrof a.9.1{r0}, score
        ld   r0, #hi(var_7)
        ld   r1, #lo(var_7)
        ; load t.10.1{r2}, [a.9.1{r0}]
        lde  r2, @rr0
        incw r0
        lde  r3, @rr0
        decw r0
        ; move t.8.1{r0}, t.10.1{r2}
        ld   r0, r2
        ld   r1, r3
        ; add t.8.1{r0}, 1
        incw r0
        ; addrof a.11.1{r2}, score
        ld   r2, #hi(var_7)
        ld   r3, #lo(var_7)
        ; store [a.11.1{r2}], t.8.1{r0}
        lde  @rr2, r0
        incw r2
        lde  @rr2, r1
        decw r2
        ; const t.12.1{r0}, 1
        ld   r0, #%01
        ; addrof a.13.1{r2}, scoreDirty
        ld   r2, #hi(var_19)
        ld   r3, #lo(var_19)
        ; store [a.13.1{r2}], t.12.1{r0}
        lde  @rr2, r0
        ; const index.1{r0}, 0
        ld   r0, #%00
        ; 306:2 for index < 4
        ; move index.2{r8}, index.1{r0}
        ld   r8, r0
        jr   for_40

for_40_body:
        ; addrof a.14.1{r0}, currentPiece
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.15.1{r2}, [a.14.1{r0}]
        lde  r2, @rr0
        ; addrof a.16.1{r0}, currentRotation
        ld   r0, #hi(var_4)
        ld   r1, #lo(var_4)
        ; load t.17.1{r3}, [a.16.1{r0}]
        lde  r3, @rr0
        ; move t.15.1{r0}, t.15.1{r2}
        ld   r0, r2
        ; move t.17.1{r1}, t.17.1{r3}
        ld   r1, r3
        ; move index.2{r2}, index.2{r8}
        ld   r2, r8
        ; call cell.1{r0} = shapeCell_Pu8_Pu8_Pu8[t.15.1{r0}, t.17.1{r1}, index.2{r2}] -> u8
        call shapeCell_Pu8_Pu8_Pu8
        ; addrof a.18.1{r2}, pieceY
        ld   r2, #hi(var_6)
        ld   r3, #lo(var_6)
        ; load t.19.1{r1}, [a.18.1{r2}]
        lde  r1, @rr2
        ; move t.21.1{r2}, cell.1{r0}
        ld   r2, r0
        ; shiftright t.21.1{r2}, 2
        rcf
        rrc  r2
        rcf
        rrc  r2
        ; cast t.20.1{r2}(i8), t.21.1{r2}(u8)
        ; move row.1{r9}, t.19.1{r1}
        ld   r9, r1
        ; add row.1{r9}, t.20.1{r2}
        add  r9, r2
        ; addrof a.22.1{r2}, pieceX
        ld   r2, #hi(var_5)
        ld   r3, #lo(var_5)
        ; load t.23.1{r1}, [a.22.1{r2}]
        lde  r1, @rr2
        ; and t.25.1{r0}, 3
        and  r0, #%03
        ; cast t.24.1{r0}(i8), t.25.1{r0}(u8)
        ; move column.1{r10}, t.23.1{r1}
        ld   r10, r1
        ; add column.1{r10}, t.24.1{r0}
        add  r10, r0
        ; 310:3 if visibleCell_Pi8_Pi8([ExprVarAccess[varName=row, index=2, scope=function, type=i8, varIsArray=false, location=310:18], ExprVarAccess[varName=column, index=3, scope=function, type=i8, varIsArray=false, location=310:23]])
        ; move row.1{r0}, row.1{r9}
        ld   r0, r9
        ; move column.1{r1}, column.1{r10}
        ld   r1, r10
        ; call t.26.1{r0} = visibleCell_Pi8_Pi8[row.1{r0}, column.1{r1}] -> bool
        call visibleCell_Pi8_Pi8
        ; branch t.26.1{r0} equals 0: for_40_continue
        cp   r0, #%00
        jr   eq, for_40_continue
        ; addrof a.28.1{r0}, currentPiece
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.29.1{r2}, [a.28.1{r0}]
        lde  r2, @rr0
        ; move t.27.1{r0}, t.29.1{r2}
        ld   r0, r2
        ; add t.27.1{r0}, 1
        inc  r0
        ; cast t.34.1{r1}(u8), row.1{r9}(i8)
        ld   r1, r9
        ; mul t.33.1{r1}, 10
        clr  %12
        ld   %13, r1
        ld   %14, #%00
        ld   %15, #%0a
        srp  #%10
        call %00BA ; mul
        srp  #%20
        ld   r1, %13
        ; cast t.35.1{r2}(u8), column.1{r10}(i8)
        ld   r2, r10
        ; add t.32.1{r1}, t.35.1{r2}
        add  r1, r2
        ; cast t.31.1{r1}(i16), t.32.1{r1}(u8)
        ld   r2, r1
        ld   r1, #0
        ; addrof t.30.1{r4}, board
        ld   r4, #hi(var_0)
        ld   r5, #lo(var_0)
        ; add t.30.2{r4}, t.31.1{r1}
        add  r5, r2
        adc  r4, r1
        ; store [t.30.2{r4}], t.27.1{r0}
        lde  @rr4, r0
for_40_continue:
        ; move index.4{r0}, index.2{r8}
        ld   r0, r8
        ; add index.4{r0}, 1
        inc  r0
        ; move index.2{r8}, index.4{r0}
        ld   r8, r0
for_40:
        ; branch index.2{r8} lt 4: for_40_body
        cp   r8, #%04
        jr   ult, for_40_body
        ; call cleared.1{r0} = clearLines[] -> u8
        call clearLines
        ; 316:2 if cleared == 1
        ; branch cleared.1{r0} equals 1: if_42_then
        cp   r0, #%01
        jr   eq, if_42_then
        ; branch cleared.1{r0} notequals 2: if_43_else, if_43_then
        cp   r0, #%02
        jr   ne, if_43_else
        jr   if_43_then

if_42_then:
        ; addrof a.37.1{r2}, score
        ld   r2, #hi(var_7)
        ld   r3, #lo(var_7)
        ; load t.38.1{r4}, [a.37.1{r2}]
        lde  r4, @rr2
        incw r2
        lde  r5, @rr2
        decw r2
        ; move t.36.1{r1}, t.38.1{r4}
        ld   r1, r4
        ld   r2, r5
        ; add t.36.1{r1}, 100
        add  r2, #%64
        adc  r1, #%00
        ; addrof a.39.1{r4}, score
        ld   r4, #hi(var_7)
        ld   r5, #lo(var_7)
        ; store [a.39.1{r4}], t.36.1{r1}
        lde  @rr4, r1
        incw r4
        lde  @rr4, r2
        decw r4
        jr   if_42_end

if_43_else:
        ; branch cleared.1{r0} notequals 3: if_44_else, if_44_then
        cp   r0, #%03
        jr   ne, if_44_else
        jr   if_44_then

if_43_then:
        ; addrof a.41.1{r2}, score
        ld   r2, #hi(var_7)
        ld   r3, #lo(var_7)
        ; load t.42.1{r4}, [a.41.1{r2}]
        lde  r4, @rr2
        incw r2
        lde  r5, @rr2
        decw r2
        ; move t.40.1{r1}, t.42.1{r4}
        ld   r1, r4
        ld   r2, r5
        ; add t.40.1{r1}, 300
        add  r2, #%2c
        adc  r1, #%01
        ; addrof a.43.1{r4}, score
        ld   r4, #hi(var_7)
        ld   r5, #lo(var_7)
        ; store [a.43.1{r4}], t.40.1{r1}
        lde  @rr4, r1
        incw r4
        lde  @rr4, r2
        decw r4
        jr   if_42_end

if_44_else:
        ; branch cleared.1{r0} notequals 4: if_42_end, if_45_then
        cp   r0, #%04
        jr   ne, if_42_end
        jr   if_45_then

if_44_then:
        ; addrof a.45.1{r2}, score
        ld   r2, #hi(var_7)
        ld   r3, #lo(var_7)
        ; load t.46.1{r4}, [a.45.1{r2}]
        lde  r4, @rr2
        incw r2
        lde  r5, @rr2
        decw r2
        ; move t.44.1{r1}, t.46.1{r4}
        ld   r1, r4
        ld   r2, r5
        ; add t.44.1{r1}, 500
        add  r2, #%f4
        adc  r1, #%01
        ; addrof a.47.1{r4}, score
        ld   r4, #hi(var_7)
        ld   r5, #lo(var_7)
        ; store [a.47.1{r4}], t.44.1{r1}
        lde  @rr4, r1
        incw r4
        lde  @rr4, r2
        decw r4
        jr   if_42_end

if_45_then:
        ; addrof a.49.1{r2}, score
        ld   r2, #hi(var_7)
        ld   r3, #lo(var_7)
        ; load t.50.1{r4}, [a.49.1{r2}]
        lde  r4, @rr2
        incw r2
        lde  r5, @rr2
        decw r2
        ; move t.48.1{r1}, t.50.1{r4}
        ld   r1, r4
        ld   r2, r5
        ; add t.48.1{r1}, 800
        add  r2, #%20
        adc  r1, #%03
        ; addrof a.51.1{r4}, score
        ld   r4, #hi(var_7)
        ld   r5, #lo(var_7)
        ; store [a.51.1{r4}], t.48.1{r1}
        lde  @rr4, r1
        incw r4
        lde  @rr4, r2
        decw r4
if_42_end:
        ; branch cleared.1{r0} lteq 0: if_46_end
        cp   r0, #%00
        jr   ule, if_46_end
        ; addrof a.53.1{r2}, linesCleared
        ld   r2, #hi(var_10)
        ld   r3, #lo(var_10)
        ; load t.54.1{r4}, [a.53.1{r2}]
        lde  r4, @rr2
        incw r2
        lde  r5, @rr2
        decw r2
        ; cast t.55.1{r0}(i16), cleared.1{r0}(u8)
        ld   r1, r0
        ld   r0, #0
        ; move t.52.1{r2}, t.54.1{r4}
        ld   r2, r4
        ld   r3, r5
        ; add t.52.1{r2}, t.55.1{r0}
        add  r3, r1
        adc  r2, r0
        ; addrof a.56.1{r0}, linesCleared
        ld   r0, #hi(var_10)
        ld   r1, #lo(var_10)
        ; store [a.56.1{r0}], t.52.1{r2}
        lde  @rr0, r2
        incw r0
        lde  @rr0, r3
        decw r0
        ; move t.57.1{r0}, t.59.1{r2}
        ld   r0, r2
        ld   r1, r3
        ; div t.57.1{r0}, 10
        ld   %12, r0
        ld   %13, r1
        ld   %14, #%00
        ld   %15, #%0a
        srp  #%10
        call %00E0 ; div
        srp  #%20
        ld   r0, %12
        ld   r1, %13
        ; add newLevel.1{r0}, 1
        incw r0
        ; 331:3 if newLevel > level
        ; addrof a.60.1{r2}, level
        ld   r2, #hi(var_9)
        ld   r3, #lo(var_9)
        ; load t.61.1{r4}, [a.60.1{r2}]
        lde  r4, @rr2
        incw r2
        lde  r5, @rr2
        decw r2
        ; branch newLevel.1{r0} lteq t.61.1{r4}: if_46_end
        cp   r0, r4
        jr   lt, if_46_end
        jr   ne, .lt6
        cp   r1, r5
        jr   ule, if_46_end
.lt6:
        ; store [a.63.1{r2}], t.62.1{r0}
        lde  @rr2, r0
        incw r2
        lde  @rr2, r1
        decw r2
        ; const t.64.1{r0}, 1
        ld   r0, #%01
        ; addrof a.65.1{r2}, statusDirty
        ld   r2, #hi(var_20)
        ld   r3, #lo(var_20)
        ; store [a.65.1{r2}], t.64.1{r0}
        lde  @rr2, r0
if_46_end:
        ; 336:2 if score > highscore
        ; addrof a.66.1{r0}, score
        ld   r0, #hi(var_7)
        ld   r1, #lo(var_7)
        ; load t.67.1{r2}, [a.66.1{r0}]
        lde  r2, @rr0
        incw r0
        lde  r3, @rr0
        decw r0
        ; addrof a.68.1{r0}, highscore
        ld   r0, #hi(var_8)
        ld   r1, #lo(var_8)
        ; load t.69.1{r4}, [a.68.1{r0}]
        lde  r4, @rr0
        incw r0
        lde  r5, @rr0
        decw r0
        ; branch t.67.1{r2} lteq t.69.1{r4}: if_48_end
        cp   r2, r4
        jr   lt, if_48_end
        jr   ne, .lt7
        cp   r3, r5
        jr   ule, if_48_end
.lt7:
        ; addrof a.72.1{r0}, highscore
        ld   r0, #hi(var_8)
        ld   r1, #lo(var_8)
        ; store [a.72.1{r0}], t.70.1{r2}
        lde  @rr0, r2
        incw r0
        lde  @rr0, r3
        decw r0
if_48_end:
        ; call spawnPiece[]
        call spawnPiece
        ; restore clobbered non-volatile registers
        pop  r10
        pop  r9
        pop  r8
        ret

        ; bool tryMove_Pbool
        ; arg move (bool): r0
tryMove_Pbool:
        ; save clobbered non-volatile registers
        push r8
        ; addrof a.2.1{r2}, pieceX
        ld   r2, #hi(var_5)
        ld   r3, #lo(var_5)
        ; load x.1{r1}, [a.2.1{r2}]
        lde  r1, @rr2
        ; 347:2 if move
        ; branch param.move{r0} notequals 0: if_49_then
        cp   r0, #%00
        jr   ne, if_49_then
        ; move x.2{r0}, x.1{r1}
        ld   r0, r1
        ; add x.2{r0}, 1
        inc  r0
        ; move x.3{r8}, x.2{r0}
        ld   r8, r0
        jr   if_49_end

if_49_then:
        ; move x.4{r0}, x.1{r1}
        ld   r0, r1
        ; sub x.4{r0}, 1
        dec  r0
        ; move x.3{r8}, x.4{r0}
        ld   r8, r0
if_49_end:
        ; 353:2 if !canPlace_Pu8_Pu8_Pi8_Pi8([ExprVarAccess[varName=currentPiece, index=2, scope=global, type=u8, varIsArray=false, location=353:15], ExprVarAccess[varName=currentRotation, index=4, scope=global, type=u8, varIsArray=false, location=353:29], ExprVarAccess[varName=x, index=1, scope=function, type=i8, varIsArray=false, location=353:46], ExprVarAccess[varName=pieceY, index=6, scope=global, type=i8, varIsArray=false, location=353:49]])
        ; addrof a.4.1{r0}, currentPiece
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.5.1{r2}, [a.4.1{r0}]
        lde  r2, @rr0
        ; addrof a.6.1{r0}, currentRotation
        ld   r0, #hi(var_4)
        ld   r1, #lo(var_4)
        ; load t.7.1{r3}, [a.6.1{r0}]
        lde  r3, @rr0
        ; addrof a.8.1{r0}, pieceY
        ld   r0, #hi(var_6)
        ld   r1, #lo(var_6)
        ; load t.9.1{r4}, [a.8.1{r0}]
        lde  r4, @rr0
        ; move t.5.1{r0}, t.5.1{r2}
        ld   r0, r2
        ; move t.7.1{r1}, t.7.1{r3}
        ld   r1, r3
        ; move x.3{r2}, x.3{r8}
        ld   r2, r8
        ; move t.9.1{r3}, t.9.1{r4}
        ld   r3, r4
        ; call t.3.1{r0} = canPlace_Pu8_Pu8_Pi8_Pi8[t.5.1{r0}, t.7.1{r1}, x.3{r2}, t.9.1{r3}] -> bool
        call canPlace_Pu8_Pu8_Pi8_Pi8
        ; branch t.3.1{r0} equals 0: if_50_then
        cp   r0, #%00
        jr   eq, if_50_then
        ; move t.10.1{r0}, x.3{r8}
        ld   r0, r8
        ; addrof a.11.1{r2}, pieceX
        ld   r2, #hi(var_5)
        ld   r3, #lo(var_5)
        ; store [a.11.1{r2}], t.10.1{r0}
        lde  @rr2, r0
        ; const {r0}, 1
        ld   r0, #%01
        jr   tryMove_Pbool_ret

if_50_then:
        ; const {r0}, 0
        ld   r0, #%00
tryMove_Pbool_ret:
        ; restore clobbered non-volatile registers
        pop  r8
        ret

        ; bool rotateWithKicks_Pu8
        ; arg nextRotation (u8): r0
rotateWithKicks_Pu8:
        ; save clobbered non-volatile registers
        push r8
        push r9
        push r10
        push r11
        push r12
        push r13
        ; move param.nextRotation{r8}, nextRotation{r0}
        ld   r8, r0
        ; addrof a.7.1{r0}, pieceY
        ld   r0, #hi(var_6)
        ld   r1, #lo(var_6)
        ; load t.8.1{r9}, [a.7.1{r0}]
        lde  r9, @rr0
        ; addrof a.10.1{r0}, currentPiece
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.11.1{r2}, [a.10.1{r0}]
        lde  r2, @rr0
        ; addrof a.12.1{r0}, currentRotation
        ld   r0, #hi(var_4)
        ld   r1, #lo(var_4)
        ; load t.13.1{r3}, [a.12.1{r0}]
        lde  r3, @rr0
        ; move t.11.1{r0}, t.11.1{r2}
        ld   r0, r2
        ; move t.13.1{r1}, t.13.1{r3}
        ld   r1, r3
        ; call t.9.1{r0} = lowestRow_Pu8_Pu8[t.11.1{r0}, t.13.1{r1}] -> i8
        call lowestRow_Pu8_Pu8
        ; add t.6.1{r9}, t.9.1{r0}
        add  r9, r0
        ; addrof a.15.1{r0}, currentPiece
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.16.1{r2}, [a.15.1{r0}]
        lde  r2, @rr0
        ; move t.16.1{r0}, t.16.1{r2}
        ld   r0, r2
        ; move param.nextRotation{r1}, param.nextRotation{r8}
        ld   r1, r8
        ; call t.14.1{r0} = lowestRow_Pu8_Pu8[t.16.1{r0}, param.nextRotation{r1}] -> i8
        call lowestRow_Pu8_Pu8
        ; sub nextY.1{r9}, t.14.1{r0}
        sub  r9, r0
        ; 363:2 if canPlace_Pu8_Pu8_Pi8_Pi8([ExprVarAccess[varName=currentPiece, index=2, scope=global, type=u8, varIsArray=false, location=363:14], ExprVarAccess[varName=nextRotation, index=0, scope=parameter, type=u8, varIsArray=false, location=363:28], ExprVarAccess[varName=pieceX, index=5, scope=global, type=i8, varIsArray=false, location=363:42], ExprVarAccess[varName=nextY, index=1, scope=function, type=i8, varIsArray=false, location=363:50]])
        ; addrof a.18.1{r0}, currentPiece
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.19.1{r2}, [a.18.1{r0}]
        lde  r2, @rr0
        ; addrof a.20.1{r0}, pieceX
        ld   r0, #hi(var_5)
        ld   r1, #lo(var_5)
        ; load t.21.1{r3}, [a.20.1{r0}]
        lde  r3, @rr0
        ; move t.19.1{r0}, t.19.1{r2}
        ld   r0, r2
        ; move param.nextRotation{r1}, param.nextRotation{r8}
        ld   r1, r8
        ; move t.21.1{r2}, t.21.1{r3}
        ld   r2, r3
        ; move nextY.1{r3}, nextY.1{r9}
        ld   r3, r9
        ; call t.17.1{r0} = canPlace_Pu8_Pu8_Pi8_Pi8[t.19.1{r0}, param.nextRotation{r1}, t.21.1{r2}, nextY.1{r3}] -> bool
        call canPlace_Pu8_Pu8_Pi8_Pi8
        ; branch t.17.1{r0} notequals 0: if_51_then
        cp   r0, #%00
        jr   ne, if_51_then
        ; const yOffset.1{r0}, -1
        ld   r0, #%ff
        ; 369:2 for yOffset <= 1
        ; move yOffset.2{r10}, yOffset.1{r0}
        ld   r10, r0
        jr   for_52

for_52_body:
        ; const xOffset.1{r0}, -1
        ld   r0, #%ff
        ; 370:3 for xOffset <= 1
        ; move xOffset.2{r11}, xOffset.1{r0}
        ld   r11, r0
        jr   for_53

for_53_body:
        ; branch xOffset.2{r11} notequals 0: if_54_then
        cp   r11, #%00
        jr   ne, if_54_then
        ; branch yOffset.2{r10} equals 0: for_53_continue, if_54_then
        cp   r10, #%00
        jr   eq, for_53_continue
if_54_then:
        ; addrof a.26.1{r0}, pieceX
        ld   r0, #hi(var_5)
        ld   r1, #lo(var_5)
        ; load t.27.1{r2}, [a.26.1{r0}]
        lde  r2, @rr0
        ; move x.1{r12}, t.27.1{r2}
        ld   r12, r2
        ; add x.1{r12}, xOffset.2{r11}
        add  r12, r11
        ; move y.1{r13}, nextY.1{r9}
        ld   r13, r9
        ; add y.1{r13}, yOffset.2{r10}
        add  r13, r10
        ; 374:5 if canPlace_Pu8_Pu8_Pi8_Pi8([ExprVarAccess[varName=currentPiece, index=2, scope=global, type=u8, varIsArray=false, location=374:17], ExprVarAccess[varName=nextRotation, index=0, scope=parameter, type=u8, varIsArray=false, location=374:31], ExprVarAccess[varName=x, index=4, scope=function, type=i8, varIsArray=false, location=374:45], ExprVarAccess[varName=y, index=5, scope=function, type=i8, varIsArray=false, location=374:48]])
        ; addrof a.29.1{r0}, currentPiece
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.30.1{r2}, [a.29.1{r0}]
        lde  r2, @rr0
        ; move t.30.1{r0}, t.30.1{r2}
        ld   r0, r2
        ; move param.nextRotation{r1}, param.nextRotation{r8}
        ld   r1, r8
        ; move x.1{r2}, x.1{r12}
        ld   r2, r12
        ; move y.1{r3}, y.1{r13}
        ld   r3, r13
        ; call t.28.1{r0} = canPlace_Pu8_Pu8_Pi8_Pi8[t.30.1{r0}, param.nextRotation{r1}, x.1{r2}, y.1{r3}] -> bool
        call canPlace_Pu8_Pu8_Pi8_Pi8
        ; branch t.28.1{r0} notequals 0: if_56_then, for_53_continue
        cp   r0, #%00
        jr   ne, if_56_then
for_53_continue:
        ; move xOffset.5{r0}, xOffset.2{r11}
        ld   r0, r11
        ; add xOffset.5{r0}, 1
        inc  r0
        ; move xOffset.2{r11}, xOffset.5{r0}
        ld   r11, r0
for_53:
        ; branch xOffset.2{r11} lteq 1: for_53_body
        cp   r11, #%01
        jr   le, for_53_body
        ; move yOffset.4{r0}, yOffset.2{r10}
        ld   r0, r10
        ; add yOffset.4{r0}, 1
        inc  r0
        ; move yOffset.2{r10}, yOffset.4{r0}
        ld   r10, r0
        jr   for_52

if_51_then:
        ; move t.22.1{r0}, param.nextRotation{r8}
        ld   r0, r8
        ; addrof a.23.1{r2}, currentRotation
        ld   r2, #hi(var_4)
        ld   r3, #lo(var_4)
        ; store [a.23.1{r2}], t.22.1{r0}
        lde  @rr2, r0
        ; move t.24.1{r0}, nextY.1{r9}
        ld   r0, r9
        ; addrof a.25.1{r2}, pieceY
        ld   r2, #hi(var_6)
        ld   r3, #lo(var_6)
        ; store [a.25.1{r2}], t.24.1{r0}
        lde  @rr2, r0
        ; const {r0}, 1
        ld   r0, #%01
        jr   rotateWithKicks_Pu8_ret

for_52:
        ; branch yOffset.2{r10} lteq 1: for_52_body
        cp   r10, #%01
        jr   le, for_52_body
        ; const {r0}, 0
        ld   r0, #%00
        jr   rotateWithKicks_Pu8_ret

if_56_then:
        ; move t.31.1{r1}, param.nextRotation{r8}
        ld   r1, r8
        ; addrof a.32.1{r2}, currentRotation
        ld   r2, #hi(var_4)
        ld   r3, #lo(var_4)
        ; store [a.32.1{r2}], t.31.1{r1}
        lde  @rr2, r1
        ; move t.33.1{r1}, x.1{r12}
        ld   r1, r12
        ; addrof a.34.1{r2}, pieceX
        ld   r2, #hi(var_5)
        ld   r3, #lo(var_5)
        ; store [a.34.1{r2}], t.33.1{r1}
        lde  @rr2, r1
        ; move t.35.1{r1}, y.1{r13}
        ld   r1, r13
        ; addrof a.36.1{r2}, pieceY
        ld   r2, #hi(var_6)
        ld   r3, #lo(var_6)
        ; store [a.36.1{r2}], t.35.1{r1}
        lde  @rr2, r1
        ; const {r0}, 1
        ld   r0, #%01
rotateWithKicks_Pu8_ret:
        ; restore clobbered non-volatile registers
        pop  r13
        pop  r12
        pop  r11
        pop  r10
        pop  r9
        pop  r8
        ret

        ; bool tryRotate
tryRotate:
        ; 388:9 return rotateWithKicks_Pu8([ExprBinary[op=&, type=u8, left=ExprBinary[op=+, type=u8, left=ExprVarAccess[varName=currentRotation, index=4, scope=global, type=u8, varIsArray=false, location=388:26], right=ExprIntLiteral[value=3, type=u8, location=388:44], location=388:42], right=ExprIntLiteral[value=3, type=u8, location=388:49], location=388:47]])
        ; addrof a.3.1{r0}, currentRotation
        ld   r0, #hi(var_4)
        ld   r1, #lo(var_4)
        ; load t.4.1{r2}, [a.3.1{r0}]
        lde  r2, @rr0
        ; move t.2.1{r0}, t.4.1{r2}
        ld   r0, r2
        ; add t.2.1{r0}, 3
        add  r0, #%03
        ; and t.1.1{r0}, 3
        and  r0, #%03
        ; call t.0.1{r0} = rotateWithKicks_Pu8[t.1.1{r0}] -> bool
        call rotateWithKicks_Pu8
        ret

        ; bool tryRotateClockwise
tryRotateClockwise:
        ; 393:9 return rotateWithKicks_Pu8([ExprBinary[op=&, type=u8, left=ExprBinary[op=+, type=u8, left=ExprVarAccess[varName=currentRotation, index=4, scope=global, type=u8, varIsArray=false, location=393:26], right=ExprIntLiteral[value=1, type=u8, location=393:44], location=393:42], right=ExprIntLiteral[value=3, type=u8, location=393:49], location=393:47]])
        ; addrof a.3.1{r0}, currentRotation
        ld   r0, #hi(var_4)
        ld   r1, #lo(var_4)
        ; load t.4.1{r2}, [a.3.1{r0}]
        lde  r2, @rr0
        ; move t.2.1{r0}, t.4.1{r2}
        ld   r0, r2
        ; add t.2.1{r0}, 1
        inc  r0
        ; and t.1.1{r0}, 3
        and  r0, #%03
        ; call t.0.1{r0} = rotateWithKicks_Pu8[t.1.1{r0}] -> bool
        call rotateWithKicks_Pu8
        ret

        ; void gravity
gravity:
        ; 397:2 if canPlace_Pu8_Pu8_Pi8_Pi8([ExprVarAccess[varName=currentPiece, index=2, scope=global, type=u8, varIsArray=false, location=397:14], ExprVarAccess[varName=currentRotation, index=4, scope=global, type=u8, varIsArray=false, location=397:28], ExprVarAccess[varName=pieceX, index=5, scope=global, type=i8, varIsArray=false, location=397:45], ExprBinary[op=+, type=i8, left=ExprVarAccess[varName=pieceY, index=6, scope=global, type=i8, varIsArray=false, location=397:53], right=ExprIntLiteral[value=1, type=i8, location=397:62], location=397:60]])
        ; addrof a.1.1{r0}, currentPiece
        ld   r0, #hi(var_2)
        ld   r1, #lo(var_2)
        ; load t.2.1{r2}, [a.1.1{r0}]
        lde  r2, @rr0
        ; addrof a.3.1{r0}, currentRotation
        ld   r0, #hi(var_4)
        ld   r1, #lo(var_4)
        ; load t.4.1{r3}, [a.3.1{r0}]
        lde  r3, @rr0
        ; addrof a.5.1{r0}, pieceX
        ld   r0, #hi(var_5)
        ld   r1, #lo(var_5)
        ; load t.6.1{r4}, [a.5.1{r0}]
        lde  r4, @rr0
        ; addrof a.8.1{r0}, pieceY
        ld   r0, #hi(var_6)
        ld   r1, #lo(var_6)
        ; load t.9.1{r5}, [a.8.1{r0}]
        lde  r5, @rr0
        ; add t.7.1{r5}, 1
        inc  r5
        ; move t.2.1{r0}, t.2.1{r2}
        ld   r0, r2
        ; move t.4.1{r1}, t.4.1{r3}
        ld   r1, r3
        ; move t.6.1{r2}, t.6.1{r4}
        ld   r2, r4
        ; move t.7.1{r3}, t.7.1{r5}
        ld   r3, r5
        ; call t.0.1{r0} = canPlace_Pu8_Pu8_Pi8_Pi8[t.2.1{r0}, t.4.1{r1}, t.6.1{r2}, t.7.1{r3}] -> bool
        call canPlace_Pu8_Pu8_Pi8_Pi8
        ; branch t.0.1{r0} notequals 0: if_57_then
        cp   r0, #%00
        jr   ne, if_57_then
        ; call lockActive[]
        call lockActive
        jr   gravity_ret

if_57_then:
        ; addrof a.11.1{r0}, pieceY
        ld   r0, #hi(var_6)
        ld   r1, #lo(var_6)
        ; load t.12.1{r2}, [a.11.1{r0}]
        lde  r2, @rr0
        ; move t.10.1{r0}, t.12.1{r2}
        ld   r0, r2
        ; add t.10.1{r0}, 1
        inc  r0
        ; addrof a.13.1{r2}, pieceY
        ld   r2, #hi(var_6)
        ld   r3, #lo(var_6)
        ; store [a.13.1{r2}], t.10.1{r0}
        lde  @rr2, r0
gravity_ret:
        ret

        ; void hardDrop
hardDrop:
        ; call t.0.1{r0} = dropPositionY[] -> i8
        call dropPositionY
        ; addrof a.1.1{r2}, pieceY
        ld   r2, #hi(var_6)
        ld   r3, #lo(var_6)
        ; store [a.1.1{r2}], t.0.1{r0}
        lde  @rr2, r0
        ; call lockActive[]
        call lockActive
        ret

        ; i16 fallDelay
fallDelay:
        ; const t.1.1{r0}, 400
        ld   r0, #%01
        ld   r1, #%90
        ; addrof a.2.1{r2}, level
        ld   r2, #hi(var_9)
        ld   r3, #lo(var_9)
        ; load t.3.1{r4}, [a.2.1{r2}]
        lde  r4, @rr2
        incw r2
        lde  r5, @rr2
        decw r2
        ; div delay.1{r0}, t.3.1{r4}
        ld   %12, r0
        ld   %13, r1
        ld   %14, r4
        ld   %15, r5
        srp  #%10
        call %00E0 ; div
        srp  #%20
        ld   r0, %12
        ld   r1, %13
        ; 413:2 if delay < 1
        ; branch delay.1{r0} gteq 1: if_58_end
        cp   r0, #%00
        jr   gt, if_58_end
        jr   ne, .gt8
        cp   r1, #%01
        jr   uge, if_58_end
.gt8:
        ; const delay.3{r0}, 1
        ld   r0, #%00
        ld   r1, #%01
if_58_end:
        ; 416:9 return delay
        ret

        ; void clearBoard
clearBoard:
        ; const index.1{r0}, 0
        ld   r0, #%00
        ; 420:2 for index < 160
        jr   for_59

for_59_body:
        ; const t.1.1{r1}, 0
        ld   r1, #%00
        ; cast t.3.1{r2}(i16), index.2{r0}(u8)
        ld   r3, r0
        ld   r2, #0
        ; addrof t.2.1{r4}, board
        ld   r4, #hi(var_0)
        ld   r5, #lo(var_0)
        ; add t.2.2{r4}, t.3.1{r2}
        add  r5, r3
        adc  r4, r2
        ; store [t.2.2{r4}], t.1.1{r1}
        lde  @rr4, r1
        ; add index.3{r0}, 1
        inc  r0
for_59:
        ; branch index.2{r0} lt 160: for_59_body
        cp   r0, #%a0
        jr   ult, for_59_body
        ret

        ; i16 getCharWithRepeat
getCharWithRepeat:
        ; call key.1{r0} = getCharNonBlocking[] -> i16
        call getCharNonBlocking
        ; move key.1{r2}, key.1{r0}
        ld   r3, r1
        ld   r2, r0
        ; 431:2 if key == 0
        ; branch key.1{r2} equals 0: if_60_then
        cp   r3, #%00
        jr   ne, .notEquals9
        cp   r2, #%00
        jr   eq, if_60_then
.notEquals9:
        ; 435:2 if key != previousKey
        ; addrof a.3.1{r0}, previousKey
        ld   r0, #hi(var_21)
        ld   r1, #lo(var_21)
        ; load t.4.1{r4}, [a.3.1{r0}]
        lde  r4, @rr0
        incw r0
        lde  r5, @rr0
        decw r0
        ; branch key.1{r2} equals t.4.1{r4}: if_61_end, if_61_then
        cp   r3, r5
        jr   ne, .notEquals10
        cp   r2, r4
        jr   eq, if_61_end
.notEquals10:
        jr   if_61_then

if_60_then:
        ; const t.1.1{r0}, 0
        ld   r0, #%00
        ld   r1, #%00
        ; addrof a.2.1{r2}, previousKey
        ld   r2, #hi(var_21)
        ld   r3, #lo(var_21)
        ; store [a.2.1{r2}], t.1.1{r0}
        lde  @rr2, r0
        incw r2
        lde  @rr2, r1
        decw r2
        jr   getCharWithRepeat_ret

if_61_end:
        ; branch key.1{r2} equals 80: if_62_then, or_63
        cp   r3, #%50
        jr   ne, .notEquals11
        cp   r2, #%00
        jr   eq, if_62_then
.notEquals11:
        jr   or_63

if_61_then:
        ; move t.5.1{r4}, key.1{r2}
        ld   r5, r3
        ld   r4, r2
        ; addrof a.6.1{r6}, previousKey
        ld   r6, #hi(var_21)
        ld   r7, #lo(var_21)
        ; store [a.6.1{r6}], t.5.1{r4}
        lde  @rr6, r4
        incw r6
        lde  @rr6, r5
        decw r6
        ; const t.7.1{r4}, 80
        ld   r4, #%50
        ; addrof a.8.1{r6}, repeatCounter
        ld   r6, #hi(var_22)
        ld   r7, #lo(var_22)
        ; store [a.8.1{r6}], t.7.1{r4}
        lde  @rr6, r4
        ; 438:10 return key
        ; move key.1{r0}, key.1{r2}
        ld   r0, r2
        ld   r1, r3
        jr   getCharWithRepeat_ret

or_63:
        ; branch key.1{r2} equals 112: if_62_then
        cp   r3, #%70
        jr   ne, .notEquals12
        cp   r2, #%00
        jr   eq, if_62_then
.notEquals12:
        ; 445:2 if repeatCounter > 0
        ; addrof a.11.1{r4}, repeatCounter
        ld   r4, #hi(var_22)
        ld   r5, #lo(var_22)
        ; load t.12.1{r6}, [a.11.1{r4}]
        lde  r6, @rr4
        ; branch t.12.1{r6} gt 0: if_64_then
        cp   r6, #%00
        jr   ugt, if_64_then
        ; const t.17.1{r4}, 80
        ld   r4, #%50
        ; addrof a.18.1{r6}, repeatCounter
        ld   r6, #hi(var_22)
        ld   r7, #lo(var_22)
        ; store [a.18.1{r6}], t.17.1{r4}
        lde  @rr6, r4
        ; 450:9 return key
        ; move key.1{r0}, key.1{r2}
        ld   r0, r2
        ld   r1, r3
        jr   getCharWithRepeat_ret

if_64_then:
        ; addrof a.14.1{r2}, repeatCounter
        ld   r2, #hi(var_22)
        ld   r3, #lo(var_22)
        ; load t.15.1{r4}, [a.14.1{r2}]
        lde  r4, @rr2
        ; move t.13.1{r2}, t.15.1{r4}
        ld   r2, r4
        ; sub t.13.1{r2}, 1
        dec  r2
        ; addrof a.16.1{r4}, repeatCounter
        ld   r4, #hi(var_22)
        ld   r5, #lo(var_22)
        ; store [a.16.1{r4}], t.13.1{r2}
        lde  @rr4, r2
        ; const {r0}, 0
        ld   r0, #%00
        ld   r1, #%00
        jr   getCharWithRepeat_ret

if_62_then:
        ; const t.9.1{r2}, 80
        ld   r2, #%50
        ; addrof a.10.1{r4}, repeatCounter
        ld   r4, #hi(var_22)
        ld   r5, #lo(var_22)
        ; store [a.10.1{r4}], t.9.1{r2}
        lde  @rr4, r2
        ; const {r0}, 0
        ld   r0, #%00
        ld   r1, #%00
getCharWithRepeat_ret:
        ret

        ; bool menuLoop
menuLoop:
        ; save clobbered non-volatile registers
        push r8
        push r9
        jr   while_65

or_67:
        ; branch key.1{r8} equals 113: if_66_then
        cp   r9, #%71
        jr   ne, .notEquals13
        cp   r8, #%00
        jr   eq, if_66_then
.notEquals13:
        ; branch key.1{r8} equals 32: if_68_then
        cp   r9, #%20
        jr   ne, .notEquals14
        cp   r8, #%00
        jr   eq, if_68_then
.notEquals14:
        ; branch key.1{r8} equals 13: if_68_then
        cp   r9, #%0d
        jr   ne, .notEquals15
        cp   r8, #%00
        jr   eq, if_68_then
.notEquals15:
        ; branch key.1{r8} equals 10: if_68_then
        cp   r9, #%0a
        jr   ne, .notEquals16
        cp   r8, #%00
        jr   eq, if_68_then
.notEquals16:
        ; 495:3 if gameOver && key == 82 || key == 114
        ; addrof a.1.1{r0}, gameOver
        ld   r0, #hi(var_11)
        ld   r1, #lo(var_11)
        ; load t.2.1{r2}, [a.1.1{r0}]
        lde  r2, @rr0
        ; branch t.2.1{r2} equals 0: while_65
        cp   r2, #%00
        jr   eq, while_65
        ; branch key.1{r8} equals 82: if_71_then
        cp   r9, #%52
        jr   ne, .notEquals17
        cp   r8, #%00
        jr   eq, if_71_then
.notEquals17:
        ; branch key.1{r8} equals 114: if_71_then, while_65
        cp   r9, #%72
        jr   ne, .notEquals18
        cp   r8, #%00
        jr   eq, if_71_then
.notEquals18:
while_65:
        ; call key.1{r0} = getChar[] -> i16
        call getChar
        ; move key.1{r8}, key.1{r0}
        ld   r9, r1
        ld   r8, r0
        ; 489:3 if key == 81 || key == 113
        ; branch key.1{r8} notequals 81: or_67, if_66_then
        cp   r9, #%51
        jr   ne, or_67
        cp   r8, #%00
        jr   ne, or_67
if_66_then:
        ; const {r0}, 0
        ld   r0, #%00
        jr   menuLoop_ret

if_68_then:
        ; const {r0}, 1
        ld   r0, #%01
        jr   menuLoop_ret

if_71_then:
        ; const {r0}, 1
        ld   r0, #%01
menuLoop_ret:
        ; restore clobbered non-volatile registers
        pop  r9
        pop  r8
        ret

        ; bool gameLoop
gameLoop:
        ; save clobbered non-volatile registers
        push r8
        push r9
        push r10
        push r11
        push r12
        push r13
        ; const arg.0.0{r0}, 2
        ld   r0, #%00
        ld   r1, #%02
        ; const arg.0.1{r2}, 14
        ld   r2, #%00
        ld   r3, #%0e
        ; call setCursor_Pi16_Pi16[arg.0.0{r0}, arg.0.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.4.1{r0}, [string-1]
        ld   r0, #hi(string_1)
        ld   r1, #lo(string_1)
        ; call printString_P_pu8[t.4.1{r0}]
        call printString_P_pu8
        ; const arg.2.0{r0}, 21
        ld   r0, #%00
        ld   r1, #%15
        ; call clearScreenRow_Pi16[arg.2.0{r0}]
        call clearScreenRow_Pi16
        ; const arg.3.0{r0}, 22
        ld   r0, #%00
        ld   r1, #%16
        ; call clearScreenRow_Pi16[arg.3.0{r0}]
        call clearScreenRow_Pi16
        ; call clearBoard[]
        call clearBoard
        ; const t.5.1{r0}, 0
        ld   r0, #%00
        ld   r1, #%00
        ; addrof a.6.1{r2}, score
        ld   r2, #hi(var_7)
        ld   r3, #lo(var_7)
        ; store [a.6.1{r2}], t.5.1{r0}
        lde  @rr2, r0
        incw r2
        lde  @rr2, r1
        decw r2
        ; const t.7.1{r0}, 1
        ld   r0, #%00
        ld   r1, #%01
        ; addrof a.8.1{r2}, level
        ld   r2, #hi(var_9)
        ld   r3, #lo(var_9)
        ; store [a.8.1{r2}], t.7.1{r0}
        lde  @rr2, r0
        incw r2
        lde  @rr2, r1
        decw r2
        ; const t.9.1{r0}, 0
        ld   r0, #%00
        ld   r1, #%00
        ; addrof a.10.1{r2}, linesCleared
        ld   r2, #hi(var_10)
        ld   r3, #lo(var_10)
        ; store [a.10.1{r2}], t.9.1{r0}
        lde  @rr2, r0
        incw r2
        lde  @rr2, r1
        decw r2
        ; const t.11.1{r0}, 0
        ld   r0, #%00
        ; addrof a.12.1{r2}, gameOver
        ld   r2, #hi(var_11)
        ld   r3, #lo(var_11)
        ; store [a.12.1{r2}], t.11.1{r0}
        lde  @rr2, r0
        ; addrof a.14.1{r2}, paused
        ld   r2, #hi(var_12)
        ld   r3, #lo(var_12)
        ; store [a.14.1{r2}], t.13.1{r0}
        lde  @rr2, r0
        ; const t.15.1{r0}, 1
        ld   r0, #%01
        ; addrof a.16.1{r2}, boardDirty
        ld   r2, #hi(var_18)
        ld   r3, #lo(var_18)
        ; store [a.16.1{r2}], t.15.1{r0}
        lde  @rr2, r0
        ; addrof a.18.1{r2}, scoreDirty
        ld   r2, #hi(var_19)
        ld   r3, #lo(var_19)
        ; store [a.18.1{r2}], t.17.1{r0}
        lde  @rr2, r0
        ; addrof a.20.1{r2}, statusDirty
        ld   r2, #hi(var_20)
        ld   r3, #lo(var_20)
        ; store [a.20.1{r2}], t.19.1{r0}
        lde  @rr2, r0
        ; call t.21.1{r0} = randomPiece[] -> u8
        call randomPiece
        ; addrof a.22.1{r2}, nextPiece
        ld   r2, #hi(var_3)
        ld   r3, #lo(var_3)
        ; store [a.22.1{r2}], t.21.1{r0}
        lde  @rr2, r0
        ; call spawnPiece[]
        call spawnPiece
        ; call redrawActive[]
        call redrawActive
        ; call drawScore[]
        call drawScore
        ; call drawStatus[]
        call drawStatus
        ; const fallCounter.1{r0}, 0
        ld   r0, #%00
        ld   r1, #%00
        ; 525:2 while !gameOver
        ; move fallCounter.2{r8}, fallCounter.1{r0}
        ld   r9, r1
        ld   r8, r0
        jr   while_74

while_74_body:
        ; const redrawNeeded.1{r10}, 0
        ld   r10, #%00
        ; call key.1{r0} = getCharWithRepeat[] -> i16
        call getCharWithRepeat
        ; move key.1{r11}, key.1{r0}
        ld   r12, r1
        ld   r11, r0
        ; 532:3 if key == 0 && !paused
        ; branch key.1{r11} notequals 0: if_75_end
        cp   r12, #%00
        jr   ne, if_75_end
        cp   r11, #%00
        jr   ne, if_75_end
        ; addrof a.25.1{r0}, paused
        ld   r0, #hi(var_12)
        ld   r1, #lo(var_12)
        ; load t.26.1{r2}, [a.25.1{r0}]
        lde  r2, @rr0
        ; branch t.26.1{r2} notequals 0: if_75_end
        cp   r2, #%00
        jr   ne, if_75_end
        ; add fallCounter.4{r8}, 1
        incw r8
        ; 534:4 if fallCounter >= fallDelay([])
        ; call t.27.1{r0} = fallDelay[] -> i16
        call fallDelay
        ; branch fallCounter.4{r8} lt t.27.1{r0}: if_75_end
        cp   r8, r0
        jr   lt, if_75_end
        jr   ne, .lt19
        cp   r9, r1
        jr   ult, if_75_end
.lt19:
        ; const fallCounter.5{r8}, 0
        ld   r8, #%00
        ld   r9, #%00
        ; 536:5 if !gameOver
        ; addrof a.28.1{r0}, gameOver
        ld   r0, #hi(var_11)
        ld   r1, #lo(var_11)
        ; load t.29.1{r2}, [a.28.1{r0}]
        lde  r2, @rr0
        ; branch t.29.1{r2} notequals 0: if_75_end
        cp   r2, #%00
        jr   ne, if_75_end
        ; call gravity[]
        call gravity
        ; const redrawNeeded.3{r0}, 1
        ld   r0, #%01
        ; move redrawNeeded.2{r10}, redrawNeeded.3{r0}
        ld   r10, r0
if_75_end:
        ; branch key.1{r11} equals 81: if_79_then
        cp   r12, #%51
        jr   ne, .notEquals20
        cp   r11, #%00
        jr   eq, if_79_then
.notEquals20:
        ; branch key.1{r11} equals 113: if_79_then
        cp   r12, #%71
        jr   ne, .notEquals21
        cp   r11, #%00
        jr   eq, if_79_then
.notEquals21:
        ; branch key.1{r11} lt 97: if_81_end
        cp   r11, #%00
        jr   lt, if_81_end
        jr   ne, .lt22
        cp   r12, #%61
        jr   ult, if_81_end
.lt22:
        ; branch key.1{r11} gt 122: if_81_end
        cp   r11, #%00
        jr   gt, if_81_end
        jr   ne, .gt23
        cp   r12, #%7a
        jr   ugt, if_81_end
.gt23:
        ; move key.4{r0}, key.1{r11}
        ld   r0, r11
        ld   r1, r12
        ; sub key.4{r0}, 32
        sub  r1, #%20
        sbc  r0, #%00
        ; move key.3{r11}, key.4{r0}
        ld   r12, r1
        ld   r11, r0
if_81_end:
        ; branch key.3{r11} notequals 80: if_83_end
        cp   r12, #%50
        jr   ne, if_83_end
        cp   r11, #%00
        jr   ne, if_83_end
        ; addrof a.31.1{r0}, paused
        ld   r0, #hi(var_12)
        ld   r1, #lo(var_12)
        ; load t.32.1{r2}, [a.31.1{r0}]
        lde  r2, @rr0
        ; notlog t.30.1{r0}, t.32.1{r2}
        or   r2, r2
        ld   r0, #0  ; false
        jr   nz, .24
        ld   r0, #1  ; true
.24:
        ; addrof a.33.1{r2}, paused
        ld   r2, #hi(var_12)
        ld   r3, #lo(var_12)
        ; store [a.33.1{r2}], t.30.1{r0}
        lde  @rr2, r0
        ; const fallCounter.8{r0}, 0
        ld   r0, #%00
        ld   r1, #%00
        ; const t.34.1{r2}, 1
        ld   r2, #%01
        ; addrof a.35.1{r4}, statusDirty
        ld   r4, #hi(var_20)
        ld   r5, #lo(var_20)
        ; store [a.35.1{r4}], t.34.1{r2}
        lde  @rr4, r2
        ; move fallCounter.7{r8}, fallCounter.8{r0}
        ld   r9, r1
        ld   r8, r0
if_83_end:
        ; const acted.1{r13}, 0
        ld   r13, #%00
        ; 555:3 if key != 0 && !gameOver && !paused
        ; branch key.3{r11} notequals 0: and_86
        cp   r12, #%00
        jr   ne, and_86
        cp   r11, #%00
        jr   ne, and_86
        ; move acted.2{r11}, acted.1{r13}
        ld   r11, r13
        jr   if_84_end

and_86:
        ; addrof a.36.1{r0}, gameOver
        ld   r0, #hi(var_11)
        ld   r1, #lo(var_11)
        ; load t.37.1{r2}, [a.36.1{r0}]
        lde  r2, @rr0
        ; branch t.37.1{r2} equals 0: and_85
        cp   r2, #%00
        jr   eq, and_85
        ; move acted.2{r11}, acted.1{r13}
        ld   r11, r13
        jr   if_84_end

and_85:
        ; addrof a.38.1{r0}, paused
        ld   r0, #hi(var_12)
        ld   r1, #lo(var_12)
        ; load t.39.1{r2}, [a.38.1{r0}]
        lde  r2, @rr0
        ; branch t.39.1{r2} equals 0: if_84_then
        cp   r2, #%00
        jr   eq, if_84_then
        ; move acted.2{r11}, acted.1{r13}
        ld   r11, r13
        jr   if_84_end

if_84_then:
        ; branch key.3{r11} equals 1: if_87_then
        cp   r12, #%01
        jr   ne, .notEquals25
        cp   r11, #%00
        jr   eq, if_87_then
.notEquals25:
        ; branch key.3{r11} equals 65: if_87_then
        cp   r12, #%41
        jr   ne, .notEquals26
        cp   r11, #%00
        jr   eq, if_87_then
.notEquals26:
        ; branch key.3{r11} equals 2: if_90_then
        cp   r12, #%02
        jr   ne, .notEquals27
        cp   r11, #%00
        jr   eq, if_90_then
.notEquals27:
        ; branch key.3{r11} notequals 68: if_90_else, if_90_then
        cp   r12, #%44
        jr   ne, if_90_else
        cp   r11, #%00
        jr   ne, if_90_else
        jr   if_90_then

if_87_then:
        ; 557:5 if tryMove_Pbool([ExprBoolLiteral[value=true, location=557:16]])
        ; const t.41.1{r0}, 1
        ld   r0, #%01
        ; call t.40.1{r0} = tryMove_Pbool[t.41.1{r0}] -> bool
        call tryMove_Pbool
        ; branch t.40.1{r0} equals 0: gameLoop.no_critical_edge_66, if_89_then
        cp   r0, #%00
        jr   eq, gameLoop.no_critical_edge_66
        jr   if_89_then

if_90_else:
        ; branch key.3{r11} equals 3: if_93_then, or_94
        cp   r12, #%03
        jr   ne, .notEquals28
        cp   r11, #%00
        jr   eq, if_93_then
.notEquals28:
        jr   or_94

gameLoop.no_critical_edge_66:
        ; move acted.2{r11}, acted.1{r13}
        ld   r11, r13
        jr   if_84_end

if_89_then:
        ; const acted.4{r0}, 1
        ld   r0, #%01
        ; move acted.2{r11}, acted.4{r0}
        ld   r11, r0
        jr   if_84_end

or_94:
        ; branch key.3{r11} notequals 87: if_93_else, if_93_then
        cp   r12, #%57
        jr   ne, if_93_else
        cp   r11, #%00
        jr   ne, if_93_else
        jr   if_93_then

if_90_then:
        ; 562:5 if tryMove_Pbool([ExprBoolLiteral[value=false, location=562:16]])
        ; const t.43.1{r0}, 0
        ld   r0, #%00
        ; call t.42.1{r0} = tryMove_Pbool[t.43.1{r0}] -> bool
        call tryMove_Pbool
        ; branch t.42.1{r0} equals 0: gameLoop.no_critical_edge_69, if_92_then
        cp   r0, #%00
        jr   eq, gameLoop.no_critical_edge_69
        jr   if_92_then

if_93_else:
        ; branch key.3{r11} notequals 69: if_96_else, if_96_then
        cp   r12, #%45
        jr   ne, if_96_else
        cp   r11, #%00
        jr   ne, if_96_else
        jr   if_96_then

gameLoop.no_critical_edge_69:
        ; move acted.2{r11}, acted.1{r13}
        ld   r11, r13
        jr   if_84_end

if_92_then:
        ; const acted.6{r0}, 1
        ld   r0, #%01
        ; move acted.2{r11}, acted.6{r0}
        ld   r11, r0
        jr   if_84_end

if_96_else:
        ; branch key.3{r11} equals 4: if_98_then, or_99
        cp   r12, #%04
        jr   ne, .notEquals29
        cp   r11, #%00
        jr   eq, if_98_then
.notEquals29:
        jr   or_99

if_96_then:
        ; 572:5 if tryRotateClockwise([])
        ; call t.45.1{r0} = tryRotateClockwise[] -> bool
        call tryRotateClockwise
        ; branch t.45.1{r0} equals 0: gameLoop.no_critical_edge_80, if_97_then
        cp   r0, #%00
        jr   eq, gameLoop.no_critical_edge_80
        jr   if_97_then

if_93_then:
        ; 567:5 if tryRotate([])
        ; call t.44.1{r0} = tryRotate[] -> bool
        call tryRotate
        ; branch t.44.1{r0} equals 0: gameLoop.no_critical_edge_72, if_95_then
        cp   r0, #%00
        jr   eq, gameLoop.no_critical_edge_72
        jr   if_95_then

or_99:
        ; branch key.3{r11} notequals 83: if_98_else, if_98_then
        cp   r12, #%53
        jr   ne, if_98_else
        cp   r11, #%00
        jr   ne, if_98_else
        jr   if_98_then

gameLoop.no_critical_edge_80:
        ; move acted.2{r11}, acted.1{r13}
        ld   r11, r13
        jr   if_84_end

if_97_then:
        ; const acted.9{r0}, 1
        ld   r0, #%01
        ; move acted.2{r11}, acted.9{r0}
        ld   r11, r0
        jr   if_84_end

gameLoop.no_critical_edge_72:
        ; move acted.2{r11}, acted.1{r13}
        ld   r11, r13
        jr   if_84_end

if_95_then:
        ; const acted.8{r0}, 1
        ld   r0, #%01
        ; move acted.2{r11}, acted.8{r0}
        ld   r11, r0
        jr   if_84_end

if_98_else:
        ; branch key.3{r11} equals 32: if_100_then
        cp   r12, #%20
        jr   ne, .notEquals30
        cp   r11, #%00
        jr   eq, if_100_then
.notEquals30:
        ; branch key.3{r11} equals 13: if_100_then, or_101
        cp   r12, #%0d
        jr   ne, .notEquals31
        cp   r11, #%00
        jr   eq, if_100_then
.notEquals31:
        jr   or_101

if_98_then:
        ; call gravity[]
        call gravity
        ; const acted.10{r0}, 1
        ld   r0, #%01
        ; move acted.2{r11}, acted.10{r0}
        ld   r11, r0
        jr   if_84_end

or_101:
        ; branch key.3{r11} equals 10: if_100_then
        cp   r12, #%0a
        jr   ne, .notEquals32
        cp   r11, #%00
        jr   eq, if_100_then
.notEquals32:
        ; move acted.2{r11}, acted.1{r13}
        ld   r11, r13
        jr   if_84_end

if_100_then:
        ; call hardDrop[]
        call hardDrop
        ; const acted.11{r0}, 1
        ld   r0, #%01
        ; move acted.2{r11}, acted.11{r0}
        ld   r11, r0
if_84_end:
        ; branch acted.2{r11} notequals 0: if_103_then
        cp   r11, #%00
        jr   ne, if_103_then
        ; move redrawNeeded.7{r0}, redrawNeeded.2{r10}
        ld   r0, r10
        jr   if_103_end

if_103_then:
        ; const redrawNeeded.8{r0}, 1
        ld   r0, #%01
        ; const fallCounter.11{r1}, 0
        ld   r1, #%00
        ld   r2, #%00
        ; move fallCounter.10{r8}, fallCounter.11{r1}
        ld   r9, r2
        ld   r8, r1
if_103_end:
        ; branch redrawNeeded.7{r0} equals 0: if_104_end
        cp   r0, #%00
        jr   eq, if_104_end
        ; call redrawActive[]
        call redrawActive
if_104_end:
        ; 593:3 if scoreDirty
        ; addrof a.46.1{r0}, scoreDirty
        ld   r0, #hi(var_19)
        ld   r1, #lo(var_19)
        ; load t.47.1{r2}, [a.46.1{r0}]
        lde  r2, @rr0
        ; branch t.47.1{r2} equals 0: if_105_end
        cp   r2, #%00
        jr   eq, if_105_end
        ; call drawScore[]
        call drawScore
if_105_end:
        ; 596:3 if statusDirty
        ; addrof a.48.1{r0}, statusDirty
        ld   r0, #hi(var_20)
        ld   r1, #lo(var_20)
        ; load t.49.1{r2}, [a.48.1{r0}]
        lde  r2, @rr0
        ; branch t.49.1{r2} equals 0: if_106_end
        cp   r2, #%00
        jr   eq, if_106_end
        ; call drawStatus[]
        call drawStatus
if_106_end:
        ; 599:3 if !gameOver
        ; addrof a.50.1{r0}, gameOver
        ld   r0, #hi(var_11)
        ld   r1, #lo(var_11)
        ; load t.51.1{r2}, [a.50.1{r0}]
        lde  r2, @rr0
        ; branch t.51.1{r2} notequals 0: while_74
        cp   r2, #%00
        jr   ne, while_74
        ; call waitFrame[]
        call waitFrame
while_74:
        ; addrof a.23.1{r0}, gameOver
        ld   r0, #hi(var_11)
        ld   r1, #lo(var_11)
        ; load t.24.1{r2}, [a.23.1{r0}]
        lde  r2, @rr0
        ; branch t.24.1{r2} equals 0: while_74_body
        cp   r2, #%00
        jr   eq, while_74_body
        ; const {r0}, 1
        ld   r0, #%01
        jr   gameLoop_ret

if_79_then:
        ; const {r0}, 0
        ld   r0, #%00
gameLoop_ret:
        ; restore clobbered non-volatile registers
        pop  r13
        pop  r12
        pop  r11
        pop  r10
        pop  r9
        pop  r8
        ret

        ; void drawMenu
drawMenu:
        ; const arg.0.0{r0}, 12
        ld   r0, #%0c
        ; call printChar_Pu8[arg.0.0{r0}]
        call printChar_Pu8
        ; const arg.1.0{r0}, 0
        ld   r0, #%00
        ld   r1, #%00
        ; const arg.1.1{r2}, 0
        ld   r2, #%00
        ld   r3, #%00
        ; call setCursor_Pi16_Pi16[arg.1.0{r0}, arg.1.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.1.1{r0}, [string-4]
        ld   r0, #hi(string_4)
        ld   r1, #lo(string_4)
        ; call printString_P_pu8[t.1.1{r0}]
        call printString_P_pu8
        ; const arg.3.0{r0}, 2
        ld   r0, #%00
        ld   r1, #%02
        ; const arg.3.1{r2}, 14
        ld   r2, #%00
        ld   r3, #%0e
        ; call setCursor_Pi16_Pi16[arg.3.0{r0}, arg.3.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.2.1{r0}, [string-1]
        ld   r0, #hi(string_1)
        ld   r1, #lo(string_1)
        ; call printString_P_pu8[t.2.1{r0}]
        call printString_P_pu8
        ; call clearBoard[]
        call clearBoard
        ; call drawBoard[]
        call drawBoard
        ret

        ; void main
main:
        ; begin initialize global variables
        ; const t.0.1{r0}, [string-0]
        ld   r0, #hi(string_0)
        ld   r1, #lo(string_0)
        ; addrof a.1.1{r2}, shapeData
        ld   r2, #hi(var_1)
        ld   r3, #lo(var_1)
        ; store [a.1.1{r2}], t.0.1{r0}
        lde  @rr2, r0
        incw r2
        lde  @rr2, r1
        decw r2
        ; const t.2.1{r0}, 0
        ld   r0, #%00
        ; addrof a.3.1{r2}, currentPiece
        ld   r2, #hi(var_2)
        ld   r3, #lo(var_2)
        ; store [a.3.1{r2}], t.2.1{r0}
        lde  @rr2, r0
        ; addrof a.5.1{r2}, nextPiece
        ld   r2, #hi(var_3)
        ld   r3, #lo(var_3)
        ; store [a.5.1{r2}], t.4.1{r0}
        lde  @rr2, r0
        ; addrof a.7.1{r2}, currentRotation
        ld   r2, #hi(var_4)
        ld   r3, #lo(var_4)
        ; store [a.7.1{r2}], t.6.1{r0}
        lde  @rr2, r0
        ; const t.8.1{r0}, 0
        ld   r0, #%00
        ; addrof a.9.1{r2}, pieceX
        ld   r2, #hi(var_5)
        ld   r3, #lo(var_5)
        ; store [a.9.1{r2}], t.8.1{r0}
        lde  @rr2, r0
        ; addrof a.11.1{r2}, pieceY
        ld   r2, #hi(var_6)
        ld   r3, #lo(var_6)
        ; store [a.11.1{r2}], t.10.1{r0}
        lde  @rr2, r0
        ; const t.12.1{r0}, 0
        ld   r0, #%00
        ld   r1, #%00
        ; addrof a.13.1{r2}, score
        ld   r2, #hi(var_7)
        ld   r3, #lo(var_7)
        ; store [a.13.1{r2}], t.12.1{r0}
        lde  @rr2, r0
        incw r2
        lde  @rr2, r1
        decw r2
        ; addrof a.15.1{r2}, highscore
        ld   r2, #hi(var_8)
        ld   r3, #lo(var_8)
        ; store [a.15.1{r2}], t.14.1{r0}
        lde  @rr2, r0
        incw r2
        lde  @rr2, r1
        decw r2
        ; addrof a.17.1{r2}, level
        ld   r2, #hi(var_9)
        ld   r3, #lo(var_9)
        ; store [a.17.1{r2}], t.16.1{r0}
        lde  @rr2, r0
        incw r2
        lde  @rr2, r1
        decw r2
        ; addrof a.19.1{r2}, linesCleared
        ld   r2, #hi(var_10)
        ld   r3, #lo(var_10)
        ; store [a.19.1{r2}], t.18.1{r0}
        lde  @rr2, r0
        incw r2
        lde  @rr2, r1
        decw r2
        ; const t.20.1{r0}, 0
        ld   r0, #%00
        ; addrof a.21.1{r2}, gameOver
        ld   r2, #hi(var_11)
        ld   r3, #lo(var_11)
        ; store [a.21.1{r2}], t.20.1{r0}
        lde  @rr2, r0
        ; addrof a.23.1{r2}, paused
        ld   r2, #hi(var_12)
        ld   r3, #lo(var_12)
        ; store [a.23.1{r2}], t.22.1{r0}
        lde  @rr2, r0
        ; const t.24.1{r0}, 0
        ld   r0, #%00
        ; addrof a.25.1{r2}, drawnX
        ld   r2, #hi(var_13)
        ld   r3, #lo(var_13)
        ; store [a.25.1{r2}], t.24.1{r0}
        lde  @rr2, r0
        ; addrof a.27.1{r2}, drawnY
        ld   r2, #hi(var_14)
        ld   r3, #lo(var_14)
        ; store [a.27.1{r2}], t.26.1{r0}
        lde  @rr2, r0
        ; const t.28.1{r0}, 0
        ld   r0, #%00
        ; addrof a.29.1{r2}, drawnRotation
        ld   r2, #hi(var_15)
        ld   r3, #lo(var_15)
        ; store [a.29.1{r2}], t.28.1{r0}
        lde  @rr2, r0
        ; addrof a.31.1{r2}, drawnPiece
        ld   r2, #hi(var_16)
        ld   r3, #lo(var_16)
        ; store [a.31.1{r2}], t.30.1{r0}
        lde  @rr2, r0
        ; const t.32.1{r0}, 0
        ld   r0, #%00
        ; addrof a.33.1{r2}, drawnValid
        ld   r2, #hi(var_17)
        ld   r3, #lo(var_17)
        ; store [a.33.1{r2}], t.32.1{r0}
        lde  @rr2, r0
        ; addrof a.35.1{r2}, boardDirty
        ld   r2, #hi(var_18)
        ld   r3, #lo(var_18)
        ; store [a.35.1{r2}], t.34.1{r0}
        lde  @rr2, r0
        ; addrof a.37.1{r2}, scoreDirty
        ld   r2, #hi(var_19)
        ld   r3, #lo(var_19)
        ; store [a.37.1{r2}], t.36.1{r0}
        lde  @rr2, r0
        ; addrof a.39.1{r2}, statusDirty
        ld   r2, #hi(var_20)
        ld   r3, #lo(var_20)
        ; store [a.39.1{r2}], t.38.1{r0}
        lde  @rr2, r0
        ; const t.40.1{r0}, 0
        ld   r0, #%00
        ld   r1, #%00
        ; addrof a.41.1{r2}, previousKey
        ld   r2, #hi(var_21)
        ld   r3, #lo(var_21)
        ; store [a.41.1{r2}], t.40.1{r0}
        lde  @rr2, r0
        incw r2
        lde  @rr2, r1
        decw r2
        ; const t.42.1{r0}, 0
        ld   r0, #%00
        ; addrof a.43.1{r2}, repeatCounter
        ld   r2, #hi(var_22)
        ld   r3, #lo(var_22)
        ; store [a.43.1{r2}], t.42.1{r0}
        lde  @rr2, r0
        ; end initialize global variables
        ; const arg.0.0{r0}, 7439742
        ld   r0, #%00
        ld   r1, #%71
        ld   r2, #%85
        ld   r3, #%7e
        ; call initRandom_Pi32[arg.0.0{r0}]
        call initRandom_Pi32
        ; call drawMenu[]
        call drawMenu
        ; 630:2 while true
        jr   while_108

if_109_end:
        ; 638:3 if !gameLoop([])
        ; call t.49.1{r0} = gameLoop[] -> bool
        call gameLoop
        ; branch t.49.1{r0} equals 0: while_108_break, while_108
        cp   r0, #%00
        jr   eq, while_108_break
while_108:
        ; const arg.3.0{r0}, 21
        ld   r0, #%00
        ld   r1, #%15
        ; const arg.3.1{r2}, 0
        ld   r2, #%00
        ld   r3, #%00
        ; call setCursor_Pi16_Pi16[arg.3.0{r0}, arg.3.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.46.1{r0}, [string-10]
        ld   r0, #hi(string_10)
        ld   r1, #lo(string_10)
        ; call printString_P_pu8[t.46.1{r0}]
        call printString_P_pu8
        ; const arg.5.0{r0}, 22
        ld   r0, #%00
        ld   r1, #%16
        ; const arg.5.1{r2}, 0
        ld   r2, #%00
        ld   r3, #%00
        ; call setCursor_Pi16_Pi16[arg.5.0{r0}, arg.5.1{r2}]
        call setCursor_Pi16_Pi16
        ; const t.47.1{r0}, [string-11]
        ld   r0, #hi(string_11)
        ld   r1, #lo(string_11)
        ; call printString_P_pu8[t.47.1{r0}]
        call printString_P_pu8
        ; 635:3 if !menuLoop([])
        ; call t.48.1{r0} = menuLoop[] -> bool
        call menuLoop
        ; branch t.48.1{r0} notequals 0: if_109_end, while_108_break
        cp   r0, #%00
        jr   ne, if_109_end
while_108_break:
        ; const arg.8.0{r0}, 23
        ld   r0, #%00
        ld   r1, #%17
        ; const arg.8.1{r2}, 0
        ld   r2, #%00
        ld   r3, #%00
        ; call setCursor_Pi16_Pi16[arg.8.0{r0}, arg.8.1{r2}]
        call setCursor_Pi16_Pi16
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

        ; i16 getCharNonBlocking
getCharNonBlocking:
        call %081b
        ld   r0, #0
        ld   r1, %6d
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

        ; void waitFrame
waitFrame:
        ld    r1, #%02
.outer:
        ld    r0, #%60
.inner:
        djnz  r0, .inner
        djnz  r1, .outer
        ret

        ; variable 0: board[] (u8*/160)
var_0:
        .data %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00
        .data %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00
        .data %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00
        .data %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00
        .data %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00 %00
        ; variable 1: shapeData (u8*/2)
var_1:
        .data %00 %00
        ; variable 2: currentPiece (u8/1)
var_2:
        .data %00
        ; variable 3: nextPiece (u8/1)
var_3:
        .data %00
        ; variable 4: currentRotation (u8/1)
var_4:
        .data %00
        ; variable 5: pieceX (i8/1)
var_5:
        .data %00
        ; variable 6: pieceY (i8/1)
var_6:
        .data %00
        ; variable 7: score (i16/2)
var_7:
        .data %00 %00
        ; variable 8: highscore (i16/2)
var_8:
        .data %00 %00
        ; variable 9: level (i16/2)
var_9:
        .data %00 %00
        ; variable 10: linesCleared (i16/2)
var_10:
        .data %00 %00
        ; variable 11: gameOver (bool/1)
var_11:
        .data %00
        ; variable 12: paused (bool/1)
var_12:
        .data %00
        ; variable 13: drawnX (i8/1)
var_13:
        .data %00
        ; variable 14: drawnY (i8/1)
var_14:
        .data %00
        ; variable 15: drawnRotation (u8/1)
var_15:
        .data %00
        ; variable 16: drawnPiece (u8/1)
var_16:
        .data %00
        ; variable 17: drawnValid (bool/1)
var_17:
        .data %00
        ; variable 18: boardDirty (bool/1)
var_18:
        .data %00
        ; variable 19: scoreDirty (bool/1)
var_19:
        .data %00
        ; variable 20: statusDirty (bool/1)
var_20:
        .data %00
        ; variable 21: previousKey (i16/2)
var_21:
        .data %00 %00
        ; variable 22: repeatCounter (u8/1)
var_22:
        .data %00

string_0:
        .data %05 %06 %07 %08 %06 %07 %0a %0b %01 %02 %03 %06 %02 %03 %05 %06 %01 %02 %06 %07 %01 %05 %06 %07 %03 %05 %06 %07 %00
string_1:
        .data "+----------+" %00
string_2:
        .data "Next" %00
string_3:
        .data "    " %00
string_4:
        .data "Tetris" %00
string_5:
        .data "Score: " %00
string_6:
        .data "Highscore: " %00
string_7:
        .data "Game over!" %00
string_8:
        .data "Paused" %00
string_9:
        .data "Level " %00
string_10:
        .data "Space/Enter: start" %00
string_11:
        .data "Q: quit" %00

