// Spawn talents: after M+4DD3700 has given the new field monster its talents (monster +0x90: three
// slots of {u32 talent, u32 points, u8 used}, 0xC apart), put the picked ones in. The picks are in
// rtld's free rw page at M-100: three {talent + 1, points}; 0 = leave that slot as the game made it.
// The "Spawn talent N" cheats write them. [sp] = the new monster here (all paths meet at M+4DD3B0C).
picks = -0x100
add x0, sp, #0x18                // the original instruction at M+4DD3B0C (code1), moved here by the hook
ldr x11, [sp]
cbz x11, done
add x11, x11, #0x90
adr x12, picks
mov x13, #3
slot:
ldp w14, w15, [x12], #8
cbz w14, next
sub w14, w14, #1                 // stored as talent + 1 (talent 0 exists)
stp w14, w15, [x11]
mov w16, #1
strb w16, [x11, #8]
next:
add x11, x11, #0xC
subs x13, x13, #1
b.ne slot
done:
b code1+4
