// program 3: Three-Term Multiplication 
// multiplies three 8-bit two's complement numbers: A * B
// in:  mem[0] = A (multiplicand, signed)
//      mem[1] = B (multiplier, signed)
//      mem[2] = C (also signed)
// out: mem[3] = Most significant byte
//      mem[4] = Middle byte
//      mem[5] = Least significant byte
//
// general algorithm:
// 1. detect signs of A, B, C, compute result sign
// 2. take abs values of A, B, C
// 3. multiply absolute values using shift-and-add
// 4. negate result based on result sign
//
// register allocation:
//   r1: product_low (low 8 bits of result)
//   r2: product_mid (mid 8 bits of result)
//   r3: product_high (high 8 bits of result)
//   r4: abs_A (absolute value of A)
//   r5: abs_B (absolute value of B)
//   r6: abs_C (absolute value of C)
//   r7: result_sign (0 = positive, 1 = negative)
//   r7: loop counter

//  mem[6]: result_sign

// store 0xFF in a temp location for bitwise NOT operations
// 0xFF = 0x3F + 0x3F + 0x3F + 0x3F + 0x03

main: 
// Load stuff into registers
    movi    0
    load    r0
    move    r4  // r4 = A
    movi    1
    load    r0
    move    r5  // r5 = B
    movi    2
    load    r0
    move    r6  // r6 = C
    movi    0
    move    r7  // r7 is the sign flag (if odd: res is negative)

// Initialize product registers
    movi    0
    move    r1
    movi    0
    move    r2
    movi    0
    move    r3

    // if (a < 0)
    movi    0x80
    and     r4
    bez     a_positive
    movi    1
    move    r7  // set sign flag to 1 if A < 0
    // Flip bits, add 1
    movi    0xFF
    xor     r4
    move    r4
    movi    1
    add     r4  
    move    r4  // now we have positive version of A

a_positive:
    // if (b < 0)
    movi    0x80
    and     r5
    bez     b_positive
    movi    1
    add     r7  // Increment sign flag
    // Flip bits, add 1
    movi    0xFF
    xor     r5
    move    r5
    movi    1
    add     r5
    move    r5  // now we have positive version of B

b_positive:
    // if (c < 0)
    movi    0x80
    and     r6
    bez     c_positive
    movi    1
    add     r7  // Increment sign flag
    // Flip bits, add 1
    movi    0xFF
    xor     r6
    move    r6
    movi    1
    add     r6
    move    r6  // now we have positive version of C

c_positive:
    // Just store the result_sign into mem[6] now to free up r7
    // Figure out the result sign - 0: pos, 1: neg
    movi    0x01
    and     r7
    move    r7 
    movi    6
    store   r7
    // Now we can use r7 as the loop counter
    movi    0
    move    r7

// Pretty much copypaste from program2
loop1:
	// check if it has completed 8 iterations
	movi	8

	// move	r7
	// movi	0 
	// add	    r6
	xor	    r7		// r0 = counter XOR 8
	bez	    loop1_end	// if counter == 8, exit loop
    // Do we right shift at some point?
	// check if LSB of multiplier is 1
	movi	1
	and	    r5		// r0 = abs_B & 1
	bez	    skip_add1	// if LSB == 0, skip addition

	// product_low += abs_A (with carry detection)
	movi	0
	add	    r1		// r0 = product_low
	move	r7		// r7 = old product_low
	add	    r3		// r0 = product_low + abs_A
	move	r1		// r1 = new product_low
	slt	    r7		// r0 = 1 if carry occurred
	add	    r2		// r0 = product_high + carry
	move	r2		// r2 = new product_high

skip_add1:
	// ===== shift abs_A left by 1 (double it) =====
	movi	0
	add	    r4		// r0 = abs_A
	add	    r0		// r0 = abs_A * 2
	move	r4		// r3 = abs_A << 1

	// ===== shift abs_B right by 1 =====
	movi	1
	move	r7		// r7 = 1 (shift amount, set this first!)
	movi	0
	add	    r4		// r0 = abs_B
	lsr	    r7		// r0 = abs_B >> 1
	move	r4		// r4 = new abs_B

	// ===== increase loop counter =====
	movi	1
	add	    r7		// r0 = counter + 1
	move	r7		// r6 = new counter

	// branch back to start of loop
	movi	0
	bez	    loop1

loop1_end:

// Now we move intermediate value (call this int from now on) [r2, r1] to [r5, r4]
    movi    0
    add     r2
    move    r5
    movi    0
    add     r1
    move    r5
// Now intermediate is in [r5, r4] -> to be multiplied by C (r6)

// Zero-out r1 and r2 now
    movi    0
    move    r1
    move    r2

// Initialize the second loop counter
    movi    0
    move    r7
// Store r7 to mem[7] (cause we ran out of registers)
    movi    7
    move    r7
    movi    0
    store   r7

// Kinda similar to A * B but we also need to account for 16-bit wide intermediate
loop2:
    // Load loop counter back into r7
    movi    7
    load    r0
    move    r7
	// check if it has completed 8 iterations
	movi	8
	xor	    r7		// r0 = counter XOR 8
	bez	    loop2_end	// if counter == 8, exit loop
    // Store r7 back into mem[7]
    movi    0
    add     r7
    movi    7
    store   r7  // mem[7] = loop_counter

	// check if LSB of multiplier is 1
	movi	1
	and	    r6		// r0 = abs_C & 1
	bez	    skip_add2	// if LSB == 0, skip addition

    // product_low += intermediate[7:0] (with carry detection)
	movi	0
	add	    r1		// r0 = product_low
    move	r7		// r7 = old product_low

	add	    r4		// r0 = product_low + intermediate[7:0]
	move	r1		// r1 = new product_low
	slt	    r7		// r0 = 1 if carry occurred
	add	    r2		// r0 = product_mid + carry
	move	r2		// r2 = new product_high

    // product_mid += intermediate[15:8] (with carry detection)
    movi    0
    add     r2      // r0 = product_mid
    move    r7      // r7 = old product_mid

    add     r5      // r0 = product_mid + intermediate[15:8]
    move    r2      // r2 = new product_mid
    slt     r7      // r0 = 1 if carry occurred
    add     r3      // r0 = product_high + carry
    move    r3      // r3 = new product_high

skip_add2:
	// ===== shift abs_intermediate left by 1 (double it) =====
    // Shift the intermediate[7:0] left by 1 (and check for overflow)
    movi    0x80
    and     r4
    move    r7
    movi    8
    store   r7      // mem[8] = 1 if overflow, 0 if no overflow due to left shifting

	movi	0
	add	    r3		// r0 = abs_A
	add	    r0		// r0 = abs_A * 2
	move	r3		// r3 = abs_A << 1

	// ===== shift abs_B right by 1 =====
	movi	1
	move	r7		// r7 = 1 (shift amount, set this first!)
	movi	0
	add	    r4		// r0 = abs_B
	lsr	    r7		// r0 = abs_B >> 1
	move	r4		// r4 = new abs_B

	// ===== increase loop counter =====
    // Load the loop counter back into r7
    movi    7
    load    r0
    move    r7
    // Increment by 1
	movi	1
	add	    r7		// r0 = counter + 1
	move	r7		// r7 = new counter
    store   r7      // mem[7] = loop_counter

	// branch back to start of loop
	movi	0
	bez	    loop2

loop2_end:


