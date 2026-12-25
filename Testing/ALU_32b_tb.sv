// To run test:
// % iverilog -g2012 -s ALU_32b_tb -o sim ../ALU_32b.sv ALU_32b_tb.sv && vvp sim +SEED=$RANDOM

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

    // Read +SEED=<num> from the command line, or default to 1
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

    check(5, 10, 0, 15);
    check(5, 10, 1, -5);

    print_pass(tests);

    // --------------------------------------------------
    // RANDOM TESTING
    // --------------------------------------------------
    $write("Running Random Tests...\t\t");
    tests = 0;

    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b0000, rand_in0 + rand_in1);
    end

    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b0001, rand_in0 - rand_in1);
    end

    for (int i = 0; i < 50; i++) begin
      rand_in0 = $urandom;
      rand_in1 = $urandom;
      
      check(rand_in0, rand_in1, 4'b0010, rand_in0 & rand_in1);
    end

    print_pass(tests);

    // --------------------------------------------------
    // X-PROPAGATION TESTING
    // --------------------------------------------------
    $write("Running X-propagation Tests...\t");
    tests = 0;

    check('x, 'x, 'x, 0);
    check(5, 10, 'x, 0);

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