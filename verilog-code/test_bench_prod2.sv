// program 2    CSE141L   product C = OpA * OpB  
// operands are 8-bit two's comp integers, product is 16-bit two's comp integer
// revised 2025.11.12 to resolve big/little endian question -- now conforms to the assignment writeup
//   revision also adds reset port and connection to the DUT, again to conform to the assignment writeup
module test_bench;

// connections to DUT: clk (clock), reset, start (request), done (acknowledge) 
  bit  clk,
       reset = 'b1,				 // should set your PC = 0
       start = 'b1;				 // falling edge should initiate the program
  wire done;					 // you return 1 when finished

  logic signed[ 7:0] OpA, OpB;
  logic signed[15:0] Prod;	    // holds 2-byte product		  

  DUT D1(.clk  (clk  ),	        // your design goes here
         .reset(reset),
		 .start(start),
		 .done (done )); 

  always begin
    #50ns clk = 'b1;
	#50ns clk = 'b0;
  end

  initial begin				   
    #100ns;
    // Load instruction memory with multiply program
    $readmemb("assembler/multiply.bin", D1.inst_mem.core);
    $display("First instruction: %b", D1.inst_mem.core[0]);
    $display("Second instruction: %b", D1.inst_mem.core[1]);
    OpA =  2;		           // generate operands
    OpB = -8;				   // for now, try out different values
    D1.dm.core[0] = OpA;
    D1.dm.core[1] = OpB;	   // load values into mem, copy to Tmp array
    D1.dm.core[4] = 8'hFF;     // Initialize mem[4] with 0xFF for bitwise NOT operations
    #10ns   $display("%d, %d",OpA, OpB);
    $display("Memory: mem[0]=%b (%d), mem[1]=%b (%d)", D1.dm.core[0], $signed(D1.dm.core[0]), D1.dm.core[1], $signed(D1.dm.core[1]));
// 	compute correct answers
    #10ns  Prod = OpA * OpB;		      // compute prod.
    #10ns  reset = 'b0;
	#10ns start = 'b0;
    // Check initial execution
    for(int i=0; i<5; i++) begin
      #100ns;
      $display("Init cycle %d: PC=%d, inst=%b, r0=%d, mem[4]=%d", i, D1.prog_ct, D1.inst, D1.data1, D1.dm.core[4]);
    end
    #200ns;                                         // avoid false done signals on startup
    for(int i=0; i<1000; i++) begin
      #100ns;
      if(i % 100 == 0 || D1.prog_ct == 141) $display("Cycle %d: PC=%d, inst=%b, done=%b", i, D1.prog_ct, D1.inst, done);
      // Track sign detection
      if(D1.prog_ct >= 41 && D1.prog_ct <= 45) $display("    A sign path: PC=%d, inst=%b, r0=%d, r3=%d, mem[0]=%d, dm_addr=%d, mem_out=%d, reg_write=%b",
                                                          D1.prog_ct, D1.inst, D1.data1, D1.reg_f.core[3], D1.dm.core[0], D1.dm_addr, D1.mem_out, D1.reg_write);
      if(D1.prog_ct >= 46 && D1.prog_ct <= 76) $display("    B sign path: PC=%d, inst=%b, r0=%d, r4=%d, r5=%d, r6=%d, r7=%d, mem[1]=%d, dm_addr=%d, mem_out=%d, reg_in=%d, reg_write=%b",
                                                          D1.prog_ct, D1.inst, D1.data1, D1.reg_f.core[4], D1.reg_f.core[5], D1.reg_f.core[6], D1.reg_f.core[7], D1.dm.core[1], D1.dm_addr, D1.mem_out, D1.reg_in, D1.reg_write);
      // Track initialization
      if(D1.prog_ct >= 74 && D1.prog_ct <= 82) $display("    Init path: PC=%d, inst=%b, r0=%d, r1=%d, r2=%d, r3=%d, r4=%d, r5=%d, r6=%d, r7=%d, reg_write=%b",
                                     D1.prog_ct, D1.inst, D1.data1, D1.reg_f.core[1], D1.reg_f.core[2], D1.reg_f.core[3], D1.reg_f.core[4], D1.reg_f.core[5], D1.reg_f.core[6], D1.reg_f.core[7], D1.reg_write);
      // Track first few loop iterations
      if(D1.prog_ct >= 82 && D1.prog_ct <= 113 && i < 50) $display("    Loop: PC=%d, inst=%b, r0=%d, r1=%d, r2=%d, r3=%d, r4=%d, r6=%d",
                                     D1.prog_ct, D1.inst, D1.data1, D1.reg_f.core[1], D1.reg_f.core[2], D1.reg_f.core[3], D1.reg_f.core[4], D1.reg_f.core[6]);
      // Track after loop
      if(D1.prog_ct == 114) $display("    Loop end: r1=%d, r2=%d, r5=%d",
                                      D1.reg_f.core[1], D1.reg_f.core[2], D1.reg_f.core[5]);
      // Track negation
      if(D1.prog_ct >= 117 && D1.prog_ct <= 146) $display("    Negate: PC=%d, inst=%b, r0=%d, r1=%d, r2=%d, r6=%d, r7=%d",
                                      D1.prog_ct, D1.inst, D1.data1, D1.reg_f.core[1], D1.reg_f.core[2], D1.reg_f.core[6], D1.reg_f.core[7]);
      // Track store
      if(D1.prog_ct >= 147 && D1.prog_ct <= 156) $display("    Store result: PC=%d, r1=%d, r2=%d, r0=%d", D1.prog_ct, D1.reg_f.core[1], D1.reg_f.core[2], D1.data1);
      if(done) begin
        $display("DONE at cycle %d, PC=%d", i, D1.prog_ct);
        break;
      end
    end
    if(!done) begin
      $display("ERROR: Processor did not finish! Last PC=%d", D1.prog_ct);
      $display("Instruction at PC 141 (halt): %b", D1.inst_mem.core[141]);
      $stop;
    end
    $display("Result in memory: mem[2]=%b (%d), mem[3]=%b (%d)", 
             D1.dm.core[2], $signed(D1.dm.core[2]), D1.dm.core[3], $signed(D1.dm.core[3]));
    $display("Combined result: {mem[2],mem[3]} = %b (%d)", 
             {D1.dm.core[2],D1.dm.core[3]}, $signed({D1.dm.core[2],D1.dm.core[3]}));
    $display("Expected result: %d (%b)", Prod, Prod);
    if({D1.dm.core[2],D1.dm.core[3]} == Prod)
	    $display("Yes! %d * %d = %d",OpA,OpB,Prod);
	  else
	    $display("Boo! %d * %d should = %d, got %d",OpA,OpB,Prod,$signed({D1.dm.core[2],D1.dm.core[3]}));    
    #20ns start = 'b1;
	#10ns reset = 'b1; 
	$stop;
  end


endmodule