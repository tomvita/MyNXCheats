// Spawning monsters become the picked species.
// M+4DD3700 makes a field monster from encounter row w0 (table [M+A7FFBD0], 0x1A0 a row);
// x22 = the row, species at row+0x28, read four times in the function (new monster, traits,
// skills). Uses x11-x17 only (free here). The cave copies the row to a buffer in rtld's free rw page (M-380), puts the picked
// species in the copy and hands the copy on, so every read sees it. Level and skills list stay
// the encounter's. The row pointer is not kept after the call, so one buffer does for all.
buf = -0x380
umaddl x22, w10, w9, x8          // the original instruction at M+4DD3738 (code1), moved here by the hook
mov x11, x22
adr x12, buf
mov x13, #26                      // 0x1A0 bytes, 16 a step
copy:
ldp x16, x17, [x11], #16
stp x16, x17, [x12], #16
subs x13, x13, #1
b.ne copy
adr x12, buf
ldr w13, species
str w13, [x12, #0x28]
mov x22, x12
b code1+4
species:
.word 0xDEAD0123                 // the picked species id (Make cheat writes it here)
