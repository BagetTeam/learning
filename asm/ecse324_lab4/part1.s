.global _start
.equ PIXEL_BUFFER_ADDR, 0xc8000000
.equ CHAR_BUFFER_ADDR, 0xC9000000

_start:
        bl      draw_test_screen
end:
        b       end
@ TODO: Insert VGA driver functions here.

// pre-- A1: x - coord
// pre-- A2: y - coord
// pre-- A3: c - colour
VGA_draw_point_ASM:
    cmp A1, #0
    blt done_draw_point
    ldr A4, =319
    cmp A1, A4
    bgt done_draw_point
    cmp A2, #0
    blt done_draw_point
    cmp A2, #239
    bgt done_draw_point

    ldr A4, =PIXEL_BUFFER_ADDR
    lsl A1, A1, #1
    lsl A2, A2, #10
    add A4, A4, A1
    add A4, A4, A2

    strh A3, [A4]
done_draw_point:
    bx LR


VGA_clear_pixelbuff_ASM:
    push {LR, V1-V4}
    ldr V1, =319
    mov V2, #239
    mov V3, #0 // x
    mov V4, #0 // y
draw_none_loop:
    mov A1, V3
    mov A2, V4
    mov A3, #0x0
    bl VGA_draw_point_ASM

    add V3, V3, #1
    cmp V3, V1
    movgt V3, #0
    addgt V4, V4, #1
    cmp V4, V2
    ble draw_none_loop

    pop {LR, V1-V4}
    bx LR


// pre-- A1: x - coord
// pre-- A2: y - coord
// pre-- A3: c - char
VGA_write_char_ASM:
    cmp A1, #0
    blt done_draw_char
    cmp A1, #79
    bgt done_draw_char
    cmp A2, #0
    blt done_draw_char
    cmp A2, #59
    bgt done_draw_char

    ldr A4, =CHAR_BUFFER_ADDR
    lsl A2, A2, #7
    add A4, A4, A1
    add A4, A4, A2

    strb A3, [A4]
done_draw_char:
    bx LR


VGA_clear_charbuff_ASM:
    push {LR, V1-V2}
    mov V1, #0 // x
    mov V2, #0 // y
char_none_loop:
    mov A1, V1
    mov A2, V2
    mov A3, #0x0
    bl VGA_write_char_ASM

    add V1, V1, #1
    cmp V1, #79
    movgt V1, #0
    addgt V2, V2, #1
    cmp V2, #59
    ble char_none_loop

    pop {LR, V1-V2}
    bx LR


draw_test_screen:
        push    {r4, r5, r6, r7, r8, r9, r10, lr}
        bl      VGA_clear_pixelbuff_ASM
        bl      VGA_clear_charbuff_ASM
        mov     r6, #0
        ldr     r10, .draw_test_screen_L8
        ldr     r9, .draw_test_screen_L8+4
        ldr     r8, .draw_test_screen_L8+8
        b       .draw_test_screen_L2
.draw_test_screen_L7:
        add     r6, r6, #1
        cmp     r6, #320
        beq     .draw_test_screen_L4
.draw_test_screen_L2:
        smull   r3, r7, r10, r6
        asr     r3, r6, #31
        rsb     r7, r3, r7, asr #2
        lsl     r7, r7, #5
        lsl     r5, r6, #5
        mov     r4, #0
.draw_test_screen_L3:
        smull   r3, r2, r9, r5
        add     r3, r2, r5
        asr     r2, r5, #31
        rsb     r2, r2, r3, asr #9
        orr     r2, r7, r2, lsl #11
        lsl     r3, r4, #5
        smull   r0, r1, r8, r3
        add     r1, r1, r3
        asr     r3, r3, #31
        rsb     r3, r3, r1, asr #7
        orr     r2, r2, r3
        mov     r1, r4
        mov     r0, r6
        bl      VGA_draw_point_ASM
        add     r4, r4, #1
        add     r5, r5, #32
        cmp     r4, #240
        bne     .draw_test_screen_L3
        b       .draw_test_screen_L7
.draw_test_screen_L4:
        mov     r2, #72
        mov     r1, #5
        mov     r0, #20
        bl      VGA_write_char_ASM
        mov     r2, #101
        mov     r1, #5
        mov     r0, #21
        bl      VGA_write_char_ASM
        mov     r2, #108
        mov     r1, #5
        mov     r0, #22
        bl      VGA_write_char_ASM
        mov     r2, #108
        mov     r1, #5
        mov     r0, #23
        bl      VGA_write_char_ASM
        mov     r2, #111
        mov     r1, #5
        mov     r0, #24
        bl      VGA_write_char_ASM
        mov     r2, #32
        mov     r1, #5
        mov     r0, #25
        bl      VGA_write_char_ASM
        mov     r2, #87
        mov     r1, #5
        mov     r0, #26
        bl      VGA_write_char_ASM
        mov     r2, #111
        mov     r1, #5
        mov     r0, #27
        bl      VGA_write_char_ASM
        mov     r2, #114
        mov     r1, #5
        mov     r0, #28
        bl      VGA_write_char_ASM
        mov     r2, #108
        mov     r1, #5
        mov     r0, #29
        bl      VGA_write_char_ASM
        mov     r2, #100
        mov     r1, #5
        mov     r0, #30
        bl      VGA_write_char_ASM
        mov     r2, #33
        mov     r1, #5
        mov     r0, #31
        bl      VGA_write_char_ASM
        pop     {r4, r5, r6, r7, r8, r9, r10, pc}
.draw_test_screen_L8:
        .word   1717986919
        .word   -368140053
        .word   -2004318071