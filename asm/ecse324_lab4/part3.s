// ECSE 324 Lab 4 – Part 3: Game of Life
// Ewen Gueguen
// Implemented and working: (everything)
//   - VGA_draw_line_ASM, GoL_draw_grid_ASM
//   - VGA_draw_rect_ASM, GoL_fill_gridxy_ASM
//   - GoLBoard init + GoL_draw_board_ASM
//   - Cursor (WASD, wraps at edges), spacebar toggles cell
//   - 'n' advances one generation (board wraps around at the edges)


.equ PS2_DATA_REG, 0xff200100
.equ PIXEL_BUFFER_ADDR, 0xc8000000
.equ CHAR_BUFFER_ADDR, 0xC9000000

.data
GoLBoard:
    // x 0 1 2 3 4 5 6 7 8 9 a b c d e f y
    .word 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 // 0
    .word 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 // 1
    .word 0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0 // 2
    .word 0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0 // 3
    .word 0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0 // 4
    .word 0,0,0,0,0,0,0,1,1,1,1,1,0,0,0,0 // 5
    .word 0,0,0,0,1,1,1,1,1,0,0,0,0,0,0,0 // 6
    .word 0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0 // 7
    .word 0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0 // 8
    .word 0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0 // 9
    .word 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 // a
    .word 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 // b

GoLNext:
    .space 16*12*4

Directions: // (dx, dy) pairs for the 8 neighbors
    .word -1,-1,  0,-1,  1,-1,  -1,0,  1,0,  -1,1,  0,1,  1,1

.text
// w - 1D
// a - 1C
// s - 1B
// d - 23

ACTIVE_CELL_COLOUR = 0x07E0 // green
CURSOR_COLOUR_ON_ACTIVE = 0x07FF // cyan  = green cell + blue cursor
CURSOR_COLOUR_ON_INACTIVE = 0x001F // blue  = black cell + blue cursor


.global _start
_start:
    @ bl      input_loop
    bl      VGA_clear_pixelbuff_ASM
    ldr     A1, =ACTIVE_CELL_COLOUR
    bl      GoL_draw_grid_ASM
    ldr     A1, =ACTIVE_CELL_COLOUR
    bl      GoL_draw_board_ASM

    mov V1, #0 // cursor x
    mov V2, #0 // cursor y
    ldr V3, =GoLBoard
    mov A1, V1
    mov A2, V2
    bl draw_cursor
game_logic_loop:
    bl poll_for_keypress
    cmp A1, #0x1D // w
    beq move_up
    cmp A1, #0x1C // a
    beq move_left
    cmp A1, #0x1B // s
    beq move_down
    cmp A1, #0x23 // d
    beq move_right
    cmp A1, #0x29 // space bar
    beq activate_cell
    cmp A1, #0x31 // n
    beq next_round
    b game_logic_loop

move_up:
    mov A1, V1
    mov A2, V2
    bl remove_cursor
    subs V2, V2, #1
    movmi V2, #11
    b done_moving_cursor
move_left:
    mov A1, V1
    mov A2, V2
    bl remove_cursor
    subs V1, V1, #1
    movmi V1, #15
    b done_moving_cursor
move_down:
    mov A1, V1
    mov A2, V2
    bl remove_cursor
    add V2, V2, #1
    cmp V2, #12
    moveq V2, #0
    b done_moving_cursor
move_right:
    mov A1, V1
    mov A2, V2
    bl remove_cursor
    add V1, V1, #1
    cmp V1, #16
    moveq V1, #0
done_moving_cursor:
    mov A1, V1
    mov A2, V2
    bl draw_cursor
    b game_logic_loop

activate_cell:
    lsl A3, V2, #6
    add A3, A3, V1, lsl #2
    ldr A4, [V3, A3]
    eor A4, A4, #1
    str A4, [V3, A3]

    mov A1, V1
    mov A2, V2
    bl draw_cursor

    b game_logic_loop


next_round:
    bl new_round_logic
    mov A1, V1 // cell under the cursor may have changed -> redraw cursor
    mov A2, V2
    bl draw_cursor
    b game_logic_loop

end:
        b       end


// A1: x, A2: y
remove_cursor:
    push {LR}
    lsl A3, A2, #6
    add A3, A3, A1, lsl #2
    ldr A3, [V3, A3]
    cmp A3, #1 // is cell active
    ldreq A3, =ACTIVE_CELL_COLOUR
    movne A3, #0x0 
    bl GoL_fill_gridxy_ASM 
    pop {LR}
    bx LR

// A1: x, A2: y
draw_cursor:
    push {LR}
    lsl A3, A2, #6
    add A3, A3, A1, lsl #2
    ldr A3, [V3, A3]
    cmp A3, #1 // is cell active
    ldreq A3, =CURSOR_COLOUR_ON_ACTIVE
    ldrne A3, =CURSOR_COLOUR_ON_INACTIVE
    bl GoL_fill_gridxy_ASM 
    pop {LR}
    bx LR


new_round_logic:
    push {V1-V5, LR}
    mov V1, #0 // x
    mov V2, #0 // y
    ldr V3, =GoLBoard
    ldr V4, =Directions
    ldr V5, =GoLNext

loop_through_board:
    // count neighbors
    mov A1, #0 // count
    mov A2, #0 // byte index into Directions (0, 8, ..., 56)
loop_through_neighbors:
    ldr A3, [V4, A2] // dx
    add A3, V1, A3 // nx = x + dx
    add A4, A2, #4
    ldr A4, [V4, A4] // dy
    add A4, V2, A4 // ny = y + dy
    cmp A3, #0 // neighbor off the board 
    movlt A3, #15
    cmp A3, #15
    movgt A3, #0
    cmp A4, #0
    movlt A4, #11
    cmp A4, #11
    movgt A4, #0
    lsl A4, A4, #6
    add A4, A4, A3, lsl #2
    ldr A4, [V3, A4] // GoLBoard[ny][nx]
    cmp A4, #1
    addeq A1, A1, #1

    add A2, A2, #8
    cmp A2, #64
    blt loop_through_neighbors

    // new state
    lsl A2, V2, #6 // offset of (x, y), used by both branches below
    add A2, A2, V1, lsl #2
    ldr A4, [V3, A2] // current state
    cmp A4, #1
    beq check_active

    // INACTIVE STATE CONTROL (N = 3 -> active)
    cmp A1, #3
    moveq A4, #1
    str A4, [V5, A2] 
    b done_check_neighbors
check_active:
    // ACTIVE STATE CONTROL (N = 2-3 -> active, else inactive)
    mov A4, #0
    cmp A1, #2
    moveq A4, #1
    cmp A1, #3
    moveq A4, #1
    str A4, [V5, A2] 

done_check_neighbors:
    add V1, V1, #1
    cmp V1, #16
    moveq V1, #0
    addeq V2, V2, #1
    cmp V2, #12
    blt loop_through_board

    // copy GoLNext -> GoLBoard, repainting only the cells that changed
    mov V1, #0 // byte offset into the boards (0 .. 764)
copy_next_loop:
    ldr A3, [V5, V1] // new state
    ldr A4, [V3, V1] // old state
    cmp A3, A4
    beq copy_next_skip
    str A3, [V3, V1]

    cmp A3, #1
    ldreq A3, =ACTIVE_CELL_COLOUR
    movne A3, #0x0
    lsr A1, V1, #2
    and A1, A1, #15 // x = (offset / 4) % 16
    lsr A2, V1, #6 // y = offset / 64
    bl GoL_fill_gridxy_ASM
copy_next_skip:
    add V1, V1, #4
    cmp V1, #768 // 16 * 12 * 4
    blt copy_next_loop

    pop {V1-V5, LR}
    bx LR



@ TODO: copy VGA driver here.

// pre-- A1: x - coord
// pre-- A2: y - coord
// pre-- A3: c - colour
VGA_draw_point_ASM:
    cmp A1, #0
    blt done_draw_point
    cmp A1, #320
    bge done_draw_point
    cmp A2, #0
    blt done_draw_point
    cmp A2, #240
    bge done_draw_point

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


// pre-- A1: x1
// pre-- A2: y1
// pre-- A3: x2
// pre-- A4: y2
// pre-- [sp]: c - colour (5th arg, pushed by caller; caller pops it after)
VGA_draw_line_ASM:
    push {V1-V7, LR} // 32 bytes (8 reg)
    ldr  V5, [sp, #32] // c
    mov  V1, A1 // x
    mov  V2, A2 // y
    mov  V3, A3 // x2
    mov  V4, A4 // y2

    // x step = +1, -1 or 0
    subs V6, V3, V1
    movgt V6, #1
    movlt V6, #-1
    // y step
    subs V7, V4, V2
    movgt V7, #1
    movlt V7, #-1

draw_line_loop:
    mov  A1, V1
    mov  A2, V2
    mov  A3, V5
    bl   VGA_draw_point_ASM

    cmp  V1, V3 // reached (x2, y2)? -> done
    cmpeq V2, V4
    beq  draw_line_done

    cmp  V1, V3 
    addne V1, V1, V6
    cmp  V2, V4
    addne V2, V2, V7
    b    draw_line_loop

draw_line_done:
    pop  {V1-V7, LR}
    bx   LR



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


// post-- A1: character pressed
poll_for_keypress:
    push {V1, LR}
    sub sp, sp, #4 // reserve 4 bytes (keeps sp word-aligned)
    mov V1, #0
poll_loop:
    mov A1, sp 
    bl read_PS2_data_ASM
    cmp A1, #0
    beq poll_loop

    ldrb A1, [sp]
    // check for breaks (and ignore them)
    cmp A1, #0xF0
    moveq V1, #1
    beq poll_loop
    cmp V1, #1
    moveq V1, #0
    beq poll_loop

    cmp A1, #0xE0 // ignore extended key prefix
    beq poll_loop

    add sp, sp, #4
    pop {V1, LR}
    bx LR


// pre-- A1: c - colour
// 320 x 240 -> 16x12 -> each cell is 20x20 (line on its left/top pixel, 19x19 interior)
GoL_draw_grid_ASM:
    push {V1-V2, LR}
    mov  V1, #0 // x / y (where we draw line)
    mov  V2, A1 // c

draw_grid_loop:
    cmp V1, #240 
    bge draw_grid_vert
    // horizontal line
    push {V2} // 5th arg
    mov A1, #0
    mov A2, V1
    ldr A3, =319
    mov A4, V1
    bl VGA_draw_line_ASM
    add sp, sp, #4 // pop for 5th arg
draw_grid_vert:
    // vertical line
    push {V2}
    mov A1, V1
    mov A2, #0
    mov A3, V1
    mov A4, #239
    bl VGA_draw_line_ASM
    add sp, sp, #4

    add V1, V1, #20
    cmp V1, #320
    blt draw_grid_loop

    pop {V1-V2, LR}
    bx LR


// pre-- A1: x1
// pre-- A2: y1
// pre-- A3: x2
// pre-- A4: y2
// pre-- [sp]: c - colour (5th arg, pushed by caller; caller pops it after)
VGA_draw_rect_ASM:
    push {LR, V1-V5} // 6 reg (24 bytes)

    cmp A1, A3
    movle V1, A1
    movle V3, A3
    movgt V1, A3
    movgt V3, A1
    cmp A2, A4
    movle V2, A2 
    movle V4, A4 
    movgt V2, A4
    movgt V4, A2 

    ldr V5, [sp, #24]
draw_rect_line_loop:
    push {V5}
    mov A1, V1
    mov A2, V2
    mov A3, V1
    mov A4, V4
    bl VGA_draw_line_ASM
    add sp, sp, #4

    cmp V1, V3 
    addne V1, V1, #1
    bne draw_rect_line_loop

draw_rect_done:
    pop {LR, V1-V5}
    bx LR


// pre-- A1: x
// pre-- A2: y
// pre-- A3: c - colour 
GoL_fill_gridxy_ASM:
    push {LR}
    cmp A1, #0
    blt fill_gridxy_done
    cmp A1, #15
    bgt fill_gridxy_done
    cmp A2, #0
    blt fill_gridxy_done
    cmp A2, #11
    bgt fill_gridxy_done

    mov A4, #20
    mul A1, A1, A4
    mul A2, A2, A4 
    add A1, A1, #1
    add A2, A2, #1
    push {A3}
    add A3, A1, #18
    add A4, A2, #18
    bl VGA_draw_rect_ASM
    add sp, sp, #4
fill_gridxy_done:
    pop {LR}
    bx LR



//pre-- A1: c - colour
GoL_draw_board_ASM:
    push {LR, V1-V4}
    ldr V1, =GoLBoard
    mov V2, #0 // x
    mov V3, #0 // y
    mov V4, A1 // c

draw_board_loop:
    lsl A3, V3, #6
    add A3, A3, V2, lsl #2
    ldr A3, [V1, A3]
    cmp A3, #1
    beq draw_point_on_board
done_draw_board:
    add V2, V2, #1
    cmp V2, #16
    moveq V2, #0
    addeq V3, V3, #1
    cmp V3, #12
    blt draw_board_loop

    pop {LR, V1-V4}
    bx LR

draw_point_on_board:
    mov A1, V2
    mov A2, V3
    mov A3, V4
    bl GoL_fill_gridxy_ASM
    b done_draw_board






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