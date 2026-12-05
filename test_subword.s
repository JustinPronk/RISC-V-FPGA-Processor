# Sub-word load/store test for the RV32I core.
# Word W = 0x80FF7F01 at byte address 256 (mem[64]):
#   byte0 = 0x01, byte1 = 0x7F, byte2 = 0xFF, byte3 = 0x80
#   half0 = 0x7F01 (positive), half1 = 0x80FF (negative)
# Load results are stored to mem[0..12]; store results are left in mem[65..68].
	.text
	.globl _start
_start:
	lui   x1, 0x80FF8
	addi  x1, x1, -255        # x1 = 0x80FF7F01
	sw    x1, 256(x0)

	lb    x3, 256(x0)
	sw    x3, 0(x0)           # mem[0]  lb  off0 -> 0x00000001
	lb    x3, 257(x0)
	sw    x3, 4(x0)           # mem[1]  lb  off1 -> 0x0000007F
	lb    x3, 258(x0)
	sw    x3, 8(x0)           # mem[2]  lb  off2 -> 0xFFFFFFFF (sign-extend)
	lb    x3, 259(x0)
	sw    x3, 12(x0)          # mem[3]  lb  off3 -> 0xFFFFFF80 (sign-extend)

	lbu   x3, 256(x0)
	sw    x3, 16(x0)          # mem[4]  lbu off0 -> 0x00000001
	lbu   x3, 257(x0)
	sw    x3, 20(x0)          # mem[5]  lbu off1 -> 0x0000007F
	lbu   x3, 258(x0)
	sw    x3, 24(x0)          # mem[6]  lbu off2 -> 0x000000FF (zero-extend)
	lbu   x3, 259(x0)
	sw    x3, 28(x0)          # mem[7]  lbu off3 -> 0x00000080 (zero-extend)

	lh    x3, 256(x0)
	sw    x3, 32(x0)          # mem[8]  lh  low  -> 0x00007F01
	lh    x3, 258(x0)
	sw    x3, 36(x0)          # mem[9]  lh  high -> 0xFFFF80FF (sign-extend)

	lhu   x3, 256(x0)
	sw    x3, 40(x0)          # mem[10] lhu low  -> 0x00007F01
	lhu   x3, 258(x0)
	sw    x3, 44(x0)          # mem[11] lhu high -> 0x000080FF (zero-extend)

	lw    x3, 256(x0)
	sw    x3, 48(x0)          # mem[12] lw       -> 0x80FF7F01

	# sb: write each byte lane of a fresh word (mem[65] = byte addr 260)
	addi  x2, x0, 0xAB
	sb    x2, 260(x0)
	addi  x4, x0, 0xCD
	sb    x4, 261(x0)
	addi  x5, x0, 0xEF
	sb    x5, 262(x0)
	addi  x6, x0, 0x12
	sb    x6, 263(x0)         # mem[65] = 0x12EFCDAB

	# sb must leave the other three bytes alone (mem[66] = byte addr 264)
	sw    x1, 264(x0)
	sb    x2, 265(x0)         # mem[66] = 0x80FFAB01

	# sh: low half and high half; upper register bits must not leak
	lui   x7, 0x01234
	addi  x7, x7, 0x567       # x7 = 0x01234567
	sw    x1, 268(x0)
	sh    x7, 268(x0)         # mem[67] = 0x80FF4567
	sw    x1, 272(x0)
	sh    x7, 274(x0)         # mem[68] = 0x45677F01

halt:
	beq   x0, x0, halt
