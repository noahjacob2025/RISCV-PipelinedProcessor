// To run test:
// % iverilog -g2012 -s Register_tb -o sim ../src/Register.sv Register_tb.sv && vvp sim +SEED=$RANDOM

module Register_tb;

  // ==================================================
  // INPUTS AND OUTPUTS - To Edit
  // ==================================================
  parameter WIDTH = 32;
  logic clk;
  logic rst;
  logic en;
  logic [WIDTH-1:0] d;
  logic [WIDTH-1:0] q;

  // ==================================================
  // TESTING VARIABLES - Do Not Edit
  // ==================================================
  int tests = 0;
  int total_tests = 0;

  task print_pass(input int count);
    $display("\033[1;32m%4d / %-4d tests PASSED\033[0m", count, count);
  endtask

  // ==================================================
  // INSTANTIATE DUT - To Edit
  // ==================================================
  Register #(
    .WIDTH(WIDTH)
  ) dut (
    .*
  );

  // ==================================================
  // CHECK TASK - To Edit
  // ==================================================
  task check (
    input logic rst_,
    input logic en_,
    input logic [WIDTH-1:0] d_,
    input logic [WIDTH-1:0] q_
  );

    rst = rst_;
    en  = en_;
    d   = d_;

    #8;

    tests++;
    total_tests++;

    if (q !== q_) begin
      $display("\033[1;31mFAILED (Test %0d)\033[0m    Inputs: rst=%b en=%b d=%h | q=%h    Expected: q=%h", tests, rst_, en_, d_, q, q_);
      $fatal;
    end

    #2;
  endtask

  // ==================================================
  // CLOCK GENERATION - Use for modules with sequential logic
  // ==================================================
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  // ==================================================
  // MAIN TEST SEQUENCE - To Edit
  // ==================================================
  initial begin
    // Local variables for random testing
    logic rand_rst;
    logic rand_en;
    logic [WIDTH-1:0] rand_d;
    logic [WIDTH-1:0] expected_q;

    // Read +SEED=<num> from the command line or default to 1
    int seed;
    if (!$value$plusargs("SEED=%d", seed)) begin
      seed = 1;
    end
    void'($urandom(seed)); // Seed this thread's RNG
    $display("Using random seed: %0d", seed);

    rst = 1;
    en  = 0;
    d   = 0;

    @(posedge clk);
    #1;

    expected_q = 0;

    // --------------------------------------------------
    // DIRECTED TESTING
    // --------------------------------------------------
    $write("Running Directed Tests...\t");
    tests = 0;

    //   rst en            d               q
    // Normal register activity
    check(1, 1, 32'h0000_0000, 32'h0000_0000);
    check(0, 1, 32'h0000_0000, 32'h0000_0000);
    check(0, 1, 32'h0000_0001, 32'h0000_0000);
    check(0, 1, 32'h0000_0000, 32'h0000_0001);
    check(0, 1, 32'h0000_0010, 32'h0000_0000);
    check(0, 1, 32'h0000_0100, 32'h0000_0010);
    check(0, 1, 32'h8372_abcd, 32'h0000_0100);
    check(0, 1, 32'h0000_0000, 32'h8372_abcd);

    // Directed values
    check(1, 1, 32'h0000_0000, 32'h0000_0000);
    check(0, 1, 32'h3333_3333, 32'h0000_0000);
    check(0, 1, 32'h5555_5555, 32'h3333_3333);
    check(0, 1, 32'haaaa_aaaa, 32'h5555_5555);
    check(0, 1, 32'hcccc_cccc, 32'haaaa_aaaa);
    check(0, 1, 32'h0f0f_0f0f, 32'hcccc_cccc);
    check(0, 1, 32'hf0f0_f0f0, 32'h0f0f_0f0f);
    check(0, 1, 32'h0000_0000, 32'hf0f0_f0f0);
    check(0, 1, 32'hffff_ffff, 32'h0000_0000);
    check(0, 1, 32'h0000_0000, 32'hffff_ffff);

    // Testing rst
    check(1, 1, 32'h0000_0000, 32'h0000_0000);
    check(1, 1, 32'h3333_3333, 32'h0000_0000);
    check(1, 1, 32'h5555_5555, 32'h0000_0000);
    check(0, 1, 32'haaaa_aaaa, 32'h0000_0000);
    check(1, 1, 32'hcccc_cccc, 32'haaaa_aaaa);
    check(0, 1, 32'h0f0f_0f0f, 32'h0000_0000);
    check(0, 1, 32'hf0f0_f0f0, 32'h0f0f_0f0f);
    check(1, 1, 32'h0010_0000, 32'hf0f0_f0f0);
    check(0, 1, 32'hffff_ffff, 32'h0000_0000);
    check(0, 1, 32'h0000_0000, 32'hffff_ffff);

    // Testing en
    check(1, 1, 32'h0000_0000, 32'h0000_0000);
    check(0, 0, 32'h3333_3333, 32'h0000_0000);
    check(0, 1, 32'h5555_5555, 32'h0000_0000);
    check(0, 1, 32'haaaa_aaaa, 32'h5555_5555);
    check(0, 0, 32'hcccc_cccc, 32'haaaa_aaaa);
    check(0, 0, 32'h0f0f_0f0f, 32'haaaa_aaaa);
    check(0, 0, 32'hf0f0_f0f0, 32'haaaa_aaaa);
    check(0, 1, 32'h0100_0000, 32'haaaa_aaaa);
    check(0, 1, 32'hffff_ffff, 32'h0100_0000);
    check(0, 1, 32'h0000_0000, 32'hffff_ffff);

    // Testing both
    check(1, 1, 32'h0000_0000, 32'h0000_0000);
    check(0, 1, 32'h3333_3333, 32'h0000_0000);
    check(1, 1, 32'h5555_5555, 32'h3333_3333);
    check(1, 0, 32'h3333_3333, 32'h0000_0000);
    check(1, 1, 32'haaaa_aaaa, 32'h0000_0000);
    check(0, 0, 32'hcccc_cccc, 32'h0000_0000);
    check(1, 1, 32'h0f0f_0f0f, 32'h0000_0000);

    print_pass(tests);

    // --------------------------------------------------
    // RANDOM TESTING
    // --------------------------------------------------
    $write("Running Random Tests...\t\t");
    tests = 0;

    expected_q = 0;

    for (int i = 0; i < 100; i++) begin
      rand_rst = $urandom_range(0, 1);
      rand_en  = $urandom_range(0, 1);
      rand_d   = $urandom;

      // Check the q for the current cycle
      check(rand_rst, rand_en, rand_d, expected_q);

      // Expected q for the next cycle
      if (rand_rst)
        expected_q = 0;
      else if (rand_en)
        expected_q = rand_d;
    end

    print_pass(tests);

    // --------------------------------------------------
    // X-PROPAGATION TESTING
    // --------------------------------------------------
    $write("Running X-propagation Tests...\t");
    tests = 0;

    check(1, 1, 0, 0);
    check('x, 'x, 'x, 0);
    check('x, 'x, 'x, 0);
    check(1, 'x, 'x, 0);
    check(0, 'x, 'x, 0);
    check(0, 1, 'x, 0);
    check(1, 1, 'x, 'x);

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
