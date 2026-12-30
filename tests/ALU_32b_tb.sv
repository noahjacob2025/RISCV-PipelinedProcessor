// To run test:
// % iverilog -g2012 -s ALU_32b_tb -o sim ../src/ALU_32b.sv ALU_32b_tb.sv && vvp sim +SEED=$RANDOM

module ALU_32b_tb;

  // ==================================================
  // INPUTS AND OUTPUTS - To Modify
  // ==================================================
  logic [31:0] in0;
  logic [31:0] in1;
  logic [3:0] op;
  logic [31:0] out;

  // ==================================================
  // TESTING VARIABLES - Do Not Edit
  // ==================================================
  int tests = 0;
  int total_tests = 0;
  
  task print_pass(input int count);
    $display("\033[1;32m%4d / %-4d tests PASSED\033[0m", count, count);
  endtask

  // ==================================================
  // INSTANTIATE DUT - To Modify
  // ==================================================
  ALU_32b dut (
    .*
  );

  // ==================================================
  // CHECK TASK - To Modify
  // ==================================================
  task check (
    input logic [31:0] in0_,
    input logic [31:0] in1_,
    input logic [3:0] op_,
    input logic [31:0] out_
  );
    in0 = in0_;
    in1 = in1_;
    op = op_;

    #1;
    tests++;
    total_tests++;

    if (out !== out_) begin
      $display("\033[1;31mFAILED (Test %0d)\033[0m    Inputs: in0=%b in1=%b op=%b | out=%b    Expected: out=%b", tests, in0_, in1_, op_, out, out_);
      $fatal;
    end
  endtask

  // ==================================================
  // MAIN TEST SEQUENCE - To Modify
  // ==================================================
  initial begin
    // Local variables for random testing
    logic [31:0] rand_in0;
    logic [31:0] rand_in1;

    // Read +SEED=<num> from the command line or default to 1
    int seed;
    if (!$value$plusargs("SEED=%d", seed)) begin
      seed = 1;
    end
    void'($urandom(seed)); // Seed this thread's RNG
    $display("Using random seed: %0d", seed);

    // --------------------------------------------------
    // DIRECTED TESTING
    // --------------------------------------------------
    $write("Running Directed Tests...\t");
    tests = 0;

    check(5, -10, 0, -5);
    check(5, -10, 1, 15);
    check(5, -10, 2, 4);
    check(5, -10, 3, -9);
    check(5, -10, 4, -13);
    check(5, -10, 5, 0);
    check(5, -10, 6, 1);
    check(5, -10, 7, 20971520);
    check(5, -10, 8, 0);
    check(5, -10, 9, 0);
    check(5, -10, 10, -50);
    check(5, -10, 11, -10);
    check(5, -10, 12, 9);
    check(5, -10, 13, 0);
    check(5, -10, 14, 0);
    check(5, -10, 15, 0);

    print_pass(tests);

    // --------------------------------------------------
    // RANDOM TESTING
    // --------------------------------------------------
    $write("Running Random Tests...\t\t");
    tests = 0;

    // add
    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b0000, rand_in0 + rand_in1);
    end

    // sub
    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b0001, rand_in0 - rand_in1);
    end

    // and
    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b0010, rand_in0 & rand_in1);
    end

    // or
    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b0011, rand_in0 | rand_in1);
    end

    // xor
    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b0100, rand_in0 ^ rand_in1);
    end

    // slt
    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b0101, ($signed(rand_in0) < $signed(rand_in1)) ? 32'd1 : 32'd0);
    end

    // sltu
    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b0110, (rand_in0 < rand_in1) ? 32'd1 : 32'd0);
    end

    // sll
    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b0111, rand_in0 << rand_in1[4:0]);
    end

    // srl
    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b1000, rand_in0 >> rand_in1[4:0]);
    end

    // sra
    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b1001, $signed(rand_in0) >>> rand_in1[4:0]);
    end

    // mul
    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b1010, rand_in0 * rand_in1);
    end

    // pass_b
    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b1011, rand_in1);
    end

    // plus_4
    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b1100, rand_in0 + 32'd4);
    end

    // default
    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b1101, 0);
    end

    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b1110, 0);
    end

    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b1111, 0);
    end

    print_pass(tests);

    // --------------------------------------------------
    // X-PROPAGATION TESTING
    // --------------------------------------------------
    $write("Running X-propagation Tests...\t");
    tests = 0;

    check('x, 'x, 'x, 0);
    check(5, 10, 'x, 0);
    check(-55, 11, 'x, 0);

    print_pass(tests);

    // --------------------------------------------------
    // FINAL SUMMARY
    // --------------------------------------------------
    $display("--------------------------------");
    $display("%0d / %0d tests passed", total_tests, total_tests);
    $display("\033[1;32mALL TESTS PASSED\033[0m");
    $display("--------------------------------");
    $finish;

  end

endmodule