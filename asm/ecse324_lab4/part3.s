.equ PS2_DATA_REG, 0xff200100
.equ PIXEL_BUFFER_ADDR, 0xc8000000
.equ CHAR_BUFFER_ADDR, 0xC9000000

.global _start
_start:
        @ bl      input_loop
        bl      VGA_clear_pixelbuff_ASM   @ start from a black screen
        ldr     A1, =0x07E0               @ c = green (RGB565)
        bl      GoL_draw_grid_ASM
end:
        b       end

@ TODO: copy VGA driver here.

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


//pre-- A1: length
//pre-- A2: dir -> 0 = hor, 1 = vert
//pre --A3: orientation -> 0 = neg dir, 1 = pos
//post-- A1: dir + Length
draw_line_encoding:
    orr A1, A2, A1, lsl #1   // A1 = A2 | (A1 << 1)
    orr A1, A3, A1, lsl #1
    bx LR


//pre-- A1: x - start
//pre-- A2: y - start
//pre-- A3: line encoding -- 0b00100101 -> dir = 0 = hor (idx 1), orient = 1 = neg (idx 0), length = 1001
//pre-- A4: c - colour
VGA_draw_line_ASM:
    push {LR, V1-V6}
    and V1, A3, #0b01   // orient (pos, neg)
    cmp V1, #0
    moveq V1, #-1
    and V2, A3, #0b10   // dir (hor, vert)
    lsr V3, A3, #2  // length
    mov V4, A1 // x
    mov V5, A2 // y
    mov V6, A4 // c
draw_line_loop:
    mov A1, V4
    mov A2, V5
    mov A3, V6
    bl VGA_draw_point_ASM
    cmp V2, #0
    addeq V4, V4, V1
    addne V5, V5, V1

    sub V3, V3, #1
    cmp V3, #0
    bgt draw_line_loop

    pop {LR, V1-V6}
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


@ TODO: insert PS/2 driver here.

// pre-- A1: char* data
// post-- A1: RValid
read_PS2_data_ASM:
    ldr A2, =PS2_DATA_REG
    ldr A2, [A2]
    lsr A3, A2, #15
    ands A3, A3, #1
    moveq A1, #0
    beq RValid_not_set
    strb A2, [A1]
    mov A1, #1
RValid_not_set:
    bx LR





// pre-- A1: c - colour
// 320 x 240 -> 16x12 -> each cell is 20x20
GoL_draw_grid_ASM:
    push {LR, V1-V5}
    mov V1, #0 // x
    mov V2, #0 // y
    mov V3, A1 // c
    ldr A1, =320
    mov A2, #0
    mov A3, #1
    bl draw_line_encoding
    mov V4, A1 // horizontal line
    ldr A1, =240
    mov A2, #1
    mov A3, #1
    bl draw_line_encoding
    mov V5, A1 // vertical line

add_lines_to_grid:
    cmp V2, #240
    bgt draw_vert_line
    // horizontal black line
    mov A1, #0
    mov A2, V2
    mov A3, V4
    mov A4, V3
    bl VGA_draw_line_ASM
draw_vert_line:
    // vertical black line
    mov A1, V1
    mov A2, #0
    mov A3, V5
    mov A4, V3
    bl VGA_draw_line_ASM

    add V1, V1, #20
    add V2, V2, #20
    cmp V1, #320
    blt add_lines_to_grid

    pop {LR, V1-V5}
    bx LR















write_hex_digit:
        push    {r4, lr}
        cmp     r2, #9
        addhi   r2, r2, #55
        addls   r2, r2, #48
        and     r2, r2, #255
        bl      VGA_write_char_ASM
        pop     {r4, pc}
write_byte:
        push {r3, r4, lr}
        ldr r4, =0xfff0
        and r3, r3, #0xff
        str r3, [r4]
        pop {r3, r4, pc}
input_loop:
        push    {r4, r5, lr}
        sub     sp, sp, #12
        bl      VGA_clear_pixelbuff_ASM
        bl      VGA_clear_charbuff_ASM
        mov     r4, #0
        mov     r5, r4
        b       .input_loop_L9
.input_loop_L13:
        ldrb    r2, [sp, #7]
        mov     r1, r4
        mov     r0, r5
        bl      write_byte
        add     r5, r5, #3
        cmp     r5, #79
        addgt   r4, r4, #1
        movgt   r5, #0
.input_loop_L8:
        cmp     r4, #59
        bgt     .input_loop_L12
.input_loop_L9:
        add     r0, sp, #7
        bl      read_PS2_data_ASM
        cmp     r0, #0
        beq     .input_loop_L8
        b       .input_loop_L13
.input_loop_L12:
        add     sp, sp, #12
        pop     {r4, r5, pc}