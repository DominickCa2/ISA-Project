// Notes from this one: 
// - Want to have slt/sgt (both not necessary)
// - Want to specify shift amount (not just one at a time)
// - Might want to have a simple break (b) - good for exiting if statements
// Register stuff
// r1: max
// r2: min
// r3: outer loop counter (i)
// r4: inner loop counter (j)
// r5: Kind of changes
// r6: diff
// r7: inner inner loop counter (k)
main: 
	movi 	0
	move 	r1
	movi 	8
 	move 	r2
	movi 	0
	move 	r3
	// in the main for loop now
loop1:
	movi	1
	add 	r3
	move 	r4
loop2:
    movi    0
    add     r3
	load 	r3 	
	move 	r5 	// r5 = datamem[i]
	load 	r4
	xor 	r5 	
	move 	r5 	// r5 = datamem[i] ^ datamem[j]

    movi    20
    move    r7
    movi    0
    add     r5
	store 	r7 	// datamem[20] = c

	movi 	0
	move 	r6 	// r6 = diff
	movi 	0
	move 	r7 	// r7 = k
loop3:
	// actually i change my mind
	// it would be nice to have a shift amount
	movi 	20
	load 	r0 	// kind of by default though (load into r0)
	move 	r5	// set r5 = c
	lsr	    r7 	// d = c >> k (r0 = r5 >> r7)
	// would be nice to have another register here - could have operand specify regs 1-8 instead of 0-7
	move 	r5
	movi 	1
	and 	r5
	add	    r6
	move 	r6 	// update diff (c: diff += (d & 1))

	movi 	1 	// check inner inner loop (k)
	add 	r7	
	move 	r7
	movi 	7
	slt 	r7 	// if 7 < k (r7): break from the loop (7 < k means k >= 8)
	bez 	loop3
	movi    0
    add     r6
	slt	    r2	// check diff < min
	bez	    notMin
	movi 	0	
	add 	r6
	move 	r2	// set max = diff
notMin:
    movi    0
    add     r1  // changed this from r2 to r1 (we're checking max now)
	slt 	r6 	// check diff > max
	bez	    notMax
	movi 	0
	add 	r6
	move 	r1	// set max = diff
notMax:
	movi 	1	// check inner loop condition (j)
	add	    r4
	move 	r4
	movi 	15
	slt 	r4	// 7 < j: don't loop again
	bez	    loop2

	movi 	1	// check outer loop condition (i)
	add 	r3
	move 	r3
	movi 	14	// 6 < i: don't loop again
	slt 	r3
	bez 	loop1

	// outside the for loop now
	movi 	17
    move    r7
    movi    0
    add     r1
	store 	r7 	// max in datamem[17]

    movi    16
    move    r7
    movi    0
    add     r2
	store	r7 	// min in datamem[16]

    halt
