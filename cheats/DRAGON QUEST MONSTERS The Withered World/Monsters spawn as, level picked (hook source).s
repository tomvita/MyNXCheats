// Spawning monsters become the picked species at the picked level, stats grown as the game grows them.
// M+4DD3700 makes a field monster from encounter row w0 (table [M+A7FFBD0], 0x1A0 a row): x22 = the
// row. The cave copies the row to M-380 (rtld's free rw page), and in the copy sets species (+0x28),
// level (+0x2C) and the six base stats (+0x40..+0x54; random bonus +0x58..+0x6C cleared):
//   stat i = cap_i * (500 + 30 * rank) * curve_i(level - 1) / 1,000,000
// cap_i = species +0x54 + 8i, rank = species +0x48 (0..8), curve id = species +0x130 + 4i,
// curve(L) = [curves + id * 0x1A0 + 0x14 + 4L]; species [M+A7FFA10] 0x228 a row, curves [M+A7FFA30].
// That is the level-up growth at M+4999F64 (factor 0.5 + 0.03 * rank, the table at [M+A827C20]).
// Uses x11-x17, x20, x23 (x20/x23: the game writes them before reading them).
buf = -0x380
umaddl x22, w10, w9, x8          // the original instruction at M+4DD3738 (code1), moved here by the hook
mov x11, x22
adr x12, buf
mov x13, #26                     // 0x1A0 bytes, 16 a step
copy:
ldp x16, x17, [x11], #16
stp x16, x17, [x12], #16
subs x13, x13, #1
b.ne copy
adr x12, buf
add x15, x12, #0x380             // main
ldr w13, species
str w13, [x12, #0x28]
ldr w14, level
str w14, [x12, #0x2C]
mov x16, #0xFA10
movk x16, #0xA7F, lsl #16
ldr x16, [x15, x16]              // species table
mov w17, #0x228
umaddl x16, w13, w17, x16        // this species
ldr w17, [x16, #0x48]            // rank
mov w11, #30
mul w17, w17, w11
add w17, w17, #500               // growth factor, per mille
mov x11, #0xFA30
movk x11, #0xA7F, lsl #16
ldr x11, [x15, x11]              // curves
sub w14, w14, #1                 // curve index = level - 1
mov x13, #0
stat:
add x15, x16, x13, lsl #2
ldr w15, [x15, #0x130]           // curve id of stat i
mov w20, #0x1A0
umaddl x15, w15, w20, x11
add x15, x15, x14, lsl #2
ldr w15, [x15, #0x14]            // curve(level - 1), per mille of the cap
add x20, x16, x13, lsl #3
ldr w20, [x20, #0x54]            // cap of stat i
mul x20, x20, x15
mul x20, x20, x17
mov x23, #0x4240
movk x23, #0xF, lsl #16          // 1,000,000
udiv x20, x20, x23
cbnz w20, nonzero
mov w20, #1
nonzero:
add x23, x12, x13, lsl #2
str w20, [x23, #0x40]            // base stat
str wzr, [x23, #0x58]            // no random bonus
add x13, x13, #1
cmp x13, #6
b.lo stat
mov x22, x12
b code1+4
species:
.word 0xDEAD0123                 // the picked species id (Make cheat writes it)
level:
.word 0xDEAD0456                 // the picked level, 1-100 (Make cheat writes it)
