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
//   r5: abs_A (left-shift overflow)
//   r6: abs_B (absolute value of B)
//   [r6, r5]: intermediate value (|A| * |B|) - 2nd part
//   r6: abs_C (absolute value of C)
//   r7: result_sign (0 = positive, 1 = negative)
//   r7: loop counter

//  mem[8]: result_sign

// store 0xFF in a temp location for bitwise NOT operations
// 0xFF = 0x3F + 0x3F + 0x3F + 0x3F + 0x03

// store 0xFF in a temp location for bitwise NOT operations
// 0xFF = 0x3F + 0x3F + 0x3F + 0x3F + 0x03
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

// Zero-out regs
movi    0
move    r1
move    r2
move    r3
move    r4
move    r5
move    r6
move    r7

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
movi	6		//  mem[4] as scratch
move	r6		// r6 = 4 (save address to r6 instead)
movi	0
add	r7		// r0 = 0 + 255 = 0xFF (restore value)
store	r6		// mem[4] = 0xFF (use r6 for address)
// Commented this out so we can use r6 for sign count

// load A and check its sign
movi	0
load	r0		// r0 = A
move	r7		// r7 = A (save original)

//  0x80 to test sign bit: 0x80 = 0x3F + 0x3F + 2
movi	0x3F		// r0 = 63
add	r0		// r0 = 126
move	r7		// r7 = 126 (save it!)
movi	2		// r0 = 2
add	r7		// r0 = 2 + 126 = 128 = 0x80
move	r6		// r6 = 0x80 (save it)
// Store 0x80 in mem[5] 
movi    7
move    r7 // overwrite r7 (we can get A later if we load from mem[0])
movi    0
add     r6
store   r7  // Now we have mem[5] = 0x80

// Now set the sign counter
movi    0
move    r6  // r6 = sign count

movi	0
load    r0
move    r3  // also set r3 = A now
// add	    r7		// r0 = A
movi    7   
load    r0  // r0 = 0x80
and	    r3		// r0 = A & 0x80 (test bit 7)
bez	    a_positive	// if bit 7 = 0, A is positive

// A is negative, set sign flag and negate A
movi	1
move	r6		// r6 = result_sign = 1 (will flip if B also negative)

// A = ~A + 1 (two's complement)
// Load 0xFF from mem[4] into a temp register
movi	6
load	r0		// r0 = 0xFF
move	r7		// r7 = 0xFF (save it)
movi	0
load	r0		// r0 = A
xor	    r7		// r0 = A XOR 0xFF = ~A (bitwise NOT)
move	r7		// r7 = ~A (save it!)
movi	1		// r0 = 1
add	    r7		// r0 = ~A + 1 = -A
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
movi    7
load    r0      // r0 = 0x80
and	    r5		// r0 = B & 0x80
bez	b_positive	// if bit 7 = 0, B is positive

// B is negative, flip result sign and negate B
movi	1
xor	    r6		// flip result_sign bit
move	r6		// update r6

//  B = ~B + 1
movi	6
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
bez	    check_c_sign

b_positive:
movi	1
load	r0		// r0 = B
move	r5		// r5 = abs_B = B

check_c_sign:
// test bit 7 of B (check if B < 0)
// 0x80 again
// Now it's stored in mem[5]
movi	2
load	r0		// reload C
move    r7 
movi    7
load    r0      // r0 = 0x80
and	    r7		// r0 = C & 0x80
bez	c_positive	// if bit 7 = 0, C is positive

// C is negative, flip result sign and negate C
movi	1
xor	    r6		// flip result_sign bit
move	r6		// update r6

//  C = ~C + 1
movi	6
load	r0		// r0 = 0xFF
move	r7		// r7 = 0xFF (save it)
movi	2
load	r0		// r0 = C
xor	    r7		// r0 = C XOR 0xFF = ~C
move    r7      // r7 = ~C
movi	1		// r0 = 1
add	    r7		// r0 = ~C + 1 = -C
move	r7		// r5 = abs_C
movi	0
bez	    init_multiply

c_positive:
movi	2
load	r0		// r0 = C
move	r7		// r5 = abs_B = C


init_multiply:
// Store |C| into mem[9]
movi    9
move    r1
movi    0
add     r7
store   r1

// init product = 0
movi	0
move	r1		// r1 = product_low = 0
move	r2		// r2 = product_high = 0

// Store the sign count into mem[8]
movi    8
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
    movi    7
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

// Right now we have [r2, r1] = |A * B|
// Move this to [r6, r5, r4] so we have room for left-shift overflow
// Also zero-out r1, r2, r3 (this will be where our result goes)
// Although those will be only loaded into memory when needed

// Move [r2, r1] to [r5, r4]
    movi    0
    add     r1
    move    r4
    movi    0
    add     r2
    move    r5

// Zero-out r6 (overflow for intermediate operand)
    movi    0
    move    r6

// Zero-out r1, r2, r3
// Store r1, r2, r3 into mem[11], mem[12], mem[13] so we free up these regs
    movi    11
    move    r7
    movi    0
    store   r7  // mem[11] = r1 = 0 (product_high)

    movi    12
    move    r7
    movi    0
    store   r7  // mem[12] = r2 = 0 (prod_mid)

    movi    13
    move    r7
    movi    0
    store   r7  // mem[13] = r3 = 0 (prod_low)

// Initialize loop counter r7 or mem[10] if no regs left
    movi    10
    move    r7
    movi    0
    store   r7    

loop2_start:
    // Check if we completed 8 iterations
    // Load loop counter from mem[10]
    movi    10
    load    r0
    move    r7
    movi    8
    xor     r7
    bez     loop2_end

    // Check if LSB of multiplier (C) is 1
    // Load |C| from mem[9]
    movi    9
    load    r0
    move    r1  // temporarily set r1 = |C|

    movi    1
    and     r1
    bez     skip_add2    // if LSB == 0, skip addition

    // product_low += inter[7:0] (Just using inter for |A * B| - intermediate value)
    // Load product_low from mem[13]
    movi    13
    load    r0
    move    r7  // r7 = old product_low
    add     r4  // r0 = product_low + inter[7:0]
    move    r2  // r2 = new product_low
    slt     r7
    move    r3  // r3 = 1 if carry occurred

    // Store new product_low back into mem[13]
    movi    13
    move    r7
    movi    0
    add     r2
    store   r7  // mem[13] = new product_low

    // Now r3 has carry - regs r1 and r2 now free
    // Load product_mid from mem[12]
    movi    12
    load    r0
    move    r1  // r1 = old product_mid
    add     r5  // r0 = product_mid + inter[15:8]
    move    r2  // r2 = new product_mid
    movi    0
    add     r3  // Add the carry bit
    add     r2
    move    r2  // r2 = new product_mid (but with carry bit this time)
    slt     r1  // r0 = 1 if carry occurred
    move    r3  // set r3 to new carry bit

    // Store new product_mid back into mem[12]
    movi    12
    move    r7
    movi    0
    add     r2
    store   r7  // mem[12] = new product_mid

    // Now r3 has carry (again) regs r1, r2 are free
    // Load product_high from mem[11]
    movi    11
    load    r0
    // Just add carry bit now
    add     r3
    // Actually also add r6
    add     r6
    move    r3  // now r3 = new product_high
    movi    11
    move    r7
    movi    0
    add     r3
    store   r7  // mem[11] = new product_high

skip_add2:
    // ===== shift abs_inter left by 1 (double it) =====
    // First check inter[7:0] (lsb) - r4
    // Load 0x80 from mem[7]
    movi    7
    load    r0
    and     r4  // r0 = inter[7:0] & 0x80
    move    r1  // now r1 = 0x80 if inter[7] = 1
    movi    7   // just trying to set up the right shift now
    move    r7
    movi    0
    add     r1
    lsr     r7  // now r0 should be either 0x00 >> 8 or 0x80 >> 8
    move    r1  // now r1 = 1 if left-shift overflows - for lsb

    // Now do the actual shift part
    movi    0
    add     r4
    add     r4
    move    r4  // Now inter[7:0] is left-shifted

    // Check inter[15:8] (msb) - r5
    // Load 0x80 from mem[7]
    movi    7
    load    r0
    and     r5
    move    r2  // now r2 = 0x80 if inter[15] = 1
    movi    7   // just trying to set up the right shift now
    move    r7
    movi    0
    add     r2
    lsr     r7  // now r0 should be either 0x00 >> 8 or 0x80 >> 8
    move    r2  // now r2 = 1 if left-shift overflows - for msb

    // Now do the actual shift part
    movi    0
    add     r5 
    add     r5  
    add     r1  // Add the carry bit from r1
    move    r5

    // Left shift inter[23:16]
    movi    0
    add     r6
    add     r6
    // Now add the carry bit from r2 to inter[23:16]
    add     r2
    move    r6
    
    // ===== shift abs_C right by 1 =====
    // Load abs_C back from mem[9]
    movi    9
    load    r0
    move    r7
    movi    1
    move    r1
    movi    0
    add     r7
    lsr     r1  // r0 = abs_C >> 1
    move    r1  // Now r1 = new abs_C
    // Store abs_C back into mem[9]
    movi    9
    move    r7
    movi    0
    add     r1
    store   r7

    // ===== increase loop counter =====
    // Load loop counter back from mem[10]
    movi    10
    load    r0
    move    r1  // now r1 = loop counter
	movi	1
	add	    r1		// r0 = counter + 1
	move	r1		// r1 = new counter
    // Store loop counter back into mem[10]
    movi    10
    move    r7
    movi    0
    add     r1
    store   r7

    // branch back to start of loop
	movi	0
	bez	    loop2_start

loop2_end:
    // Now we have mem[11] = prod_high, mem[12] = prod_mid, mem[13] = prod_low
    // All registers are free now
    // Store r1 = prod_high, r2 = prod_mid, r3 = prod_low
    movi    11
    load    r0
    move    r1  // now r1 = prod_high
    movi    12
    load    r0
    move    r2  // now r2 = prod_mid
    movi    13
    load    r0
    move    r3  // now r3 = prod_low

	// Check result_sign
	movi	8
    load    r0
    move    r6  // r6 = sign count (got back from mem[6])
	bez	    store_result	// if positive, skip negation

	// step 1 - negate 16-bit result: -(high:low) = ~(high:low) + 1
	// load 0xFF and invert low byte
	movi	6
	load	r0		// r0 = 0xFF
	move	r7		// r7 = 0xFF (save for later)
	movi	0
	add	    r3		// r0 = product_low
	xor	    r7		// r0 = product_low XOR 0xFF = ~product_low
	move	r6		// r6 = ~product_low (save it!)
	movi	1		// r0 = 1
	add	    r6		// r0 = ~product_low + 1
	move	r3		// r3 = new_low (update in place)

	// step 2 - Check for carry from low byte addition
	// carry occurred if (~product_low + 1) == 0 (product_low was 0xFF)
	// bez	    low_carried	// if new_low == 0, there was a carry
    movi    1   // Check: r3 < 1 -> Gives us 1 if r3 == 0, else 1
    move    r7
    movi    0
    add     r3  // r0 = prod_low
    slt     r7  // r0 = 1 if carry, else 0
    move    r4  // r4 stores carry bit

    // Now flip, add 1 to middle byte
    movi    6
    load    r0  
    move    r7  // r7 = 0xFF
    movi    0
    add     r2  // r0 = prod_mid
    xor     r7  // r0 = ~prod_mid
    add     r4  // add the carry bit
    move    r2

    // Check for carry in middle byte addition
    movi    1
    and     r4  // 0 if carry bit from lsb was 0, else 1
    move    r7
    movi    0
    add     r2  // r0 = prod_mid
    slt     r7  // Gives guaranteed 0 if no carry beforehand
                // Gives 1 if prod_mid == 0 and we carried before
    move        r5  // r5 stores prod_mid carry bit

    // Now flip, add 1 to highest byte
    movi    6
    load    r0
    move    r7  // r7 = 0xFF
    movi    0
    add     r1  // r1 = prod_high
    xor     r7  // r0 = ~prod_high
    add     r5  // add the carry bit
    move    r1  // now r1=new prod_high

store_result:
	// store high byte to mem[3]
	movi	5
	and	    r0		// NOP: r0 = r0 & r0, inconsequential operation
	move	r7
	movi	0
	add	    r1		// r0 = product_high
	and	    r0		// NOP
	store	r7		// mem[3] = product_high

	// store mid byte to mem[4]
	movi	4
	and	    r0		// NOP
	move	r7
	movi	0
	add	    r2		// r0 = product_mid
	and	    r0		// NOP: allow r0 write to propagate
	store	r7		// mem[4] = product_mid

    // store low byte to mem[5]
    movi	3
	and	    r0		// NOP
	move	r7
	movi	0
	add	    r3		// r0 = product_mid
	and	    r0		// NOP: allow r0 write to propagate
	store	r7		// mem[4] = product_low

// ===== halt instruction =====
halt:
	halt