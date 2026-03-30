// program 2: Two-Term Multiplication 
// multiplies two 8-bit two's complement numbers: A * B
// in:  mem[0] = A (multiplicand, signed)
//          mem[1] = B (multiplier, signed)
// out: mem[2] = high byte of result (signed)
//          mem[3] = low byte of result
//
// general algorithm:
// 1. detect signs of A and B, compute result sign
// 2. take abs values of A and B
// 3. multiply absolute values using shift-and-add
// 4. negate result based on result sign
//
// register allocation:
//   r1: product_low (low 8 bits of result)
//   r2: product_high (high 8 bits of result)
//   r3: abs_A (absolute value of A)
//   r4: abs_A (left-shift overflow)
//   r5: abs_B (absolute value of B)
//   r6: result_sign (0 = positive, 1 = negative)
//   r6: loop counter
//   r7: temporary register

// store 0xFF in a temp location for bitwise NOT operations
// 0xFF = 0x3F + 0x3F + 0x3F + 0x3F + 0x03
movi	0x3F		// r0 = 63
move	r7		// r7 = 63
add	r0		// r0 = 126
move	r7		// r7 = 126
add	r0		// r0 = 252
move	r7		// r7 = 252 (save it!)
movi	3		// r0 = 3
add	r7		// r0 = 3 + 252 = 255 = 0xFF
move	r7		// r7 = 255 (save the value!)
movi	4		//  mem[4] as scratch
move	r6		// r6 = 4 (save address to r6 instead)
movi	0
add	r7		// r0 = 0 + 255 = 0xFF (restore value)
store	r6		// mem[4] = 0xFF (use r6 for address)
// Commented this out so we can use r6 for sign count

// Load 0x80 into mem[5]
movi    0x3F
add     r0      // r0 = 126
move    r7
movi    2
add     r7      // r0 = 0x80 (128)
move    r7
movi    5
move    r6 
movi    0
add     r7
store   r6      // now mem[5] = 0x80

// Set mem[2], mem[3] to zero
movi    2
move    r7
movi    0
store   r7
movi    3
move    r7
movi    0
store   r7
// Also set mem[6] to zero
movi    6
move    r7
movi    0
store   r7

// Reset registers to zero
movi    0
move    r1
move    r2
move    r3
move    r4
move    r5
move    r6
move    r7

// load A and check its sign
movi	0
load	r0		// r0 = A
move	r7		// r7 = A (save original)

//  0x80 to test sign bit: 0x80 = 0x3F + 0x3F + 2
movi    5       // mem[5] = 0x80
load    r0
move	r6		// r6 = 0x80 (save it)

// Now set the sign counter
movi    0
move    r6  // r6 = sign count

movi	0
load    r0
move    r3  // also set r3 = A now
// add	    r7		// r0 = A
movi    5   
load    r0  // r0 = 0x80
and	    r3		// r0 = A & 0x80 (test bit 7)
bez	    a_positive	// if bit 7 = 0, A is positive

// A is negative, set sign flag and negate A
movi	1
move	r6		// r6 = result_sign = 1 (will flip if B also negative)

// A = ~A + 1 (two's complement)
// Load 0xFF from mem[4] into a temp register
movi	4
load	r0		// r0 = 0xFF
move	r7		// r7 = 0xFF (save it)
movi	0
load	r0		// r0 = A
xor	    r7		// r0 = A XOR 0xFF = ~A (bitwise NOT)
move	r3		// r3 = ~A (save it!)
movi	1		// r0 = 1
add	    r3		// r0 = ~A + 1 = -A
move	r3		// r3 = abs_A
movi	0
bez	check_b_sign

a_positive:
movi	0
move	r6		// r6 = result_sign = 0
movi	0
load	r0		// r0 = A
move	r3		// r3 = abs_A = A

// same procedure for B
check_b_sign:
movi	1
load	r0		// r0 = B
move	r7		// r7 = B (save original)

// test bit 7 of B (check if B < 0)
// 0x80 again
// Now it's stored in mem[5]
movi	1
load	r0		// reload B
move    r5 
movi    5
load    r0      // r0 = 0x80
and	    r5		// r0 = B & 0x80
bez	b_positive	// if bit 7 = 0, B is positive

// B is negative, flip result sign and negate B
movi	1
xor	    r6		// flip result_sign bit
move	r6		// update r6

//  B = ~B + 1
movi	4
load	r0		// r0 = 0xFF
move	r7		// r7 = 0xFF (save it)
movi	1
load	r0		// r0 = B
xor	    r7		// r0 = B XOR 0xFF = ~B
move	r5		// r5 = ~B (save it!)
movi	1		// r0 = 1
add	    r5		// r0 = ~B + 1 = -B
move	r5		// r5 = abs_B
movi	0
bez	init_multiply

b_positive:
movi	1
load	r0		// r0 = B
move	r5		// r5 = abs_B = B

init_multiply:
// init product = 0
movi	0
move	r1		// r1 = product_low = 0
move	r2		// r2 = product_high = 0

// Store the sign count into mem[6]
movi    6
move    r7
movi    0
add     r6
store   r7

// init loop counter = 0
movi	0
move	r6		// r6 = counter = 0

// use r3 = multiplicand (shifts left), r5 = multiplier (shifts right)
// need a temp register for shifted multiplicand high bits
// recycle r7 for temp operations

loop_start:
	// check if it has completed 8 iterations
	movi	8
	move	r7
	movi	0
	add	    r6
	xor	    r7		// r0 = counter XOR 8
	bez	    loop_end	// if counter == 8, exit loop

	// check if LSB of multiplier is 1
	movi	1
	and	    r5		// r0 = abs_B & 1
	bez	    skip_add	// if LSB == 0, skip addition

	// product_low += abs_A (with carry detection)
	movi	0
	add	    r1		// r0 = product_low
	move	r7		// r7 = old product_low
	add	    r3		// r0 = product_low + abs_A
	move	r1		// r1 = new product_low
	slt	    r7		// r0 = 1 if carry occurred
	add	    r2		// r0 = product_high + carry
    add     r4      // also add A[15:8] to product_high
	move	r2		// r2 = new product_high

skip_add:
	// ===== shift abs_A left by 1 (double it) =====
    // Load 0x80 from mem[5]
    movi    5
    load    r0
    and     r3
    bez     no_overflow // A[7] = 0 -> lsl by 1 will not overflow

    movi    0
    add     r3
    add     r3
    move    r3  // Now A[7:0] is left shifted

    movi    0
    add     r4
    add     r4
    move    r4  // now A[15:8] is left shifted

    // Now add 1 
    movi    1
    add     r4
    move    r4

    movi    0
    bez     end_shift

no_overflow:
    movi    0
    add     r3
    add     r3
    move    r3  // now A[7:0] is left shifted

    movi    0
    add     r4
    add     r4
    move    r4  // now A[15:8] is left shifted

end_shift:

	// ===== shift abs_B right by 1 =====
	movi	1
	move	r7		// r7 = 1 (shift amount, set this first!)
	movi	0
	add	    r5		// r0 = abs_B
	lsr	    r7		// r0 = abs_B >> 1
	move	r5		// r5 = new abs_B

	// ===== increase loop counter =====
	movi	1
	add	    r6		// r0 = counter + 1
	move	r6		// r6 = new counter

	// branch back to start of loop
	movi	0
	bez	    loop_start

loop_end:
	// Check result_sign
	movi	6
    load    r0
    move    r6  // r6 = sign count (got back from mem[6])
	bez	    store_result	// if positive, skip negation

	// step 1 - negate 16-bit result: -(high:low) = ~(high:low) + 1
	// load 0xFF and invert low byte
	movi	4
	load	r0		// r0 = 0xFF
	move	r7		// r7 = 0xFF (save for later)
	movi	0
	add	    r1		// r0 = product_low
	xor	    r7		// r0 = product_low XOR 0xFF = ~product_low
	move	r6		// r6 = ~product_low (save it!)
	movi	1		// r0 = 1
	add	    r6		// r0 = ~product_low + 1
	move	r1		// r1 = new_low (update in place)

	// step 2 - Check for carry from low byte addition
	// carry occurred if (~product_low + 1) == 0 (product_low was 0xFF)
	bez	    low_carried	// if new_low == 0, there was a carry

	// no carry from low byte
	movi	4
	load	r0		// r0 = 0xFF
	move	r7		// r7 = 0xFF
	movi	0
	add	    r2		// r0 = product_high
	xor	    r7		// r0 = ~product_high (no carry to add)
	move	r2		// r2 = new_high
	b	finish_negate	// unconditional jump to skip low_carried path

low_carried:
	// carry from low byte, so add 1 to inverted high byte
	movi	4
	load	r0		// r0 = 0xFF
	move	r7		// r7 = 0xFF
	movi	0
	add	r2		// r0 = product_high
	xor	r7		// r0 = ~product_high
	move	r6		// r6 = ~product_high (save it!)
	movi	1		// r0 = 1
	add	r6		// r0 = ~product_high + 1 (carry)
	move	r2		// r2 = new_high

finish_negate:
	// r1 and r2 already updated, no need to move again

store_result:
	// store high byte to mem[2]
	movi	3
	and	    r0		// NOP: r0 = r0 & r0, inconsequential operation
	move	r7
	movi	0
	add	    r2		// r0 = product_high
	and	    r0		// NOP
	store	r7		// mem[2] = product_high

	// store low byte to mem[3]
	movi	2
	and	    r0		// NOP
	move	r7
	movi	0
	add	    r1		// r0 = product_low
	and	    r0		// NOP: allow r0 write to propagate
	store	r7		// mem[3] = product_low

// ===== halt instruction =====
halt:
	halt