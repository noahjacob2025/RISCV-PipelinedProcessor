// To run test:
// % verilator --binary --timing -Wno-fatal --top-module PipelinedProcessor_tb ../src/*.sv PipelinedProcessor_tb.sv ../assembler/assembler.cpp && ./obj_dir/VPipelinedProcessor_tb

module PipelinedProcessor_tb;

  // 
  import "DPI-C" function int unsigned assemble_dpi(
    input string instruction,
    input int address
  );

  // ==================================================
  // INPUTS AND OUTPUTS - To Modify
  // ==================================================
  logic clk;
  logic rst;

  // Instruction memory interface
  logic [31:0] imem_addr;
  logic [31:0] imem_rdata;

  // Data memory interface
  logic [31:0] dmem_addr;
  logic [31:0] dmem_wdata;
  logic [31:0] dmem_rdata;
  logic dmem_val;
  logic dmem_type;

  // Trace interface
  logic trace_val;
  logic [31:0] trace_pc;
  logic trace_reg_wen;
  logic [4:0] trace_wreg;
  logic [31:0] trace_reg_wdata;
  logic trace_mem_wen;
  logic [31:0] trace_wmem;
  logic [31:0] trace_mem_wdata;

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
  PipelinedProcessor dut (
    .*
  );

  InstructionMemory imem (
    .*
  );

  DataMemory dmem (
    .clk(clk),
    .dmem_read(dmem_val && ~dmem_type),
    .dmem_write(dmem_val && dmem_type),
    .dmem_addr(dmem_addr),
    .dmem_wdata(dmem_wdata),
    .dmem_rdata(dmem_rdata)
  );

  // ==================================================
  // CHECK TASK - To Edit
  // ==================================================
  task check (
    input logic [31:0] pc_,
    input logic reg_wen_,
    input logic [4:0] wreg_,
    input logic [31:0] reg_wdata_,
    input logic mem_wen_,
    input logic [31:0] wmem_,
    input logic [31:0] mem_wdata_
  );

    // Wait for an instruction to reach writeback
    @(negedge clk);

    while (trace_val !== 1'b1) begin
      @(negedge clk);
    end

    tests++;
    total_tests++;

    if (trace_pc !== pc_ ||
        trace_reg_wen !== reg_wen_ ||
        (reg_wen_ && trace_wreg !== wreg_) ||
        (reg_wen_ && trace_reg_wdata !== reg_wdata_) ||
        trace_mem_wen !== mem_wen_ ||
        (mem_wen_ && trace_wmem !== wmem_) ||
        (mem_wen_ && trace_mem_wdata !== mem_wdata_)) begin

      $display("\033[1;31mFAILED (Test %0d)\033[0m", tests);
      $display("Result:   pc=%h reg_wen=%b wreg=%d reg_wdata=%h mem_wen=%b wmem=%h mem_wdata=%h", trace_pc, trace_reg_wen, trace_wreg, trace_reg_wdata, trace_mem_wen, trace_wmem, trace_mem_wdata);
      $display("Expected: pc=%h reg_wen=%b wreg=%d reg_wdata=%h mem_wen=%b wmem=%h mem_wdata=%h", pc_, reg_wen_, wreg_, reg_wdata_, mem_wen_, wmem_, mem_wdata_);

      $fatal;
    end
  endtask

  // Assembly task
  task asm (
    input logic [31:0] address,
    input string instruction
  );

    logic [31:0] machine_code;

    if (address >= 512 || address[1:0] != 2'b00) begin
      $display("\033[1;31mInvalid instruction address: %h\033[0m", address);
      $fatal;
    end

    machine_code = assemble_dpi(instruction, address);
    imem.mem[address[8:2]] = machine_code;

  endtask

  task reset();

    rst = 1'b1;

    // Clearing instruction memory
    for (int i = 0; i < 128; i++) begin
      imem.mem[i] = 32'h00000013;
    end

    // Clearing data memory
    for (int i = 0; i < 256; i++) begin
      dmem.mem[i] = 32'd0;
    end

    // Clearing register file
    for (int i = 0; i < 32; i++) begin
      dut.datapath.RegisterFile.regfile[i] = 32'd0;
    end

  endtask

  // ==================================================
  // CLOCK GENERATION - Use for modules with sequential logic
  // ==================================================
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  // Go task
  task go();

    @(posedge clk);
    @(negedge clk);
    rst = 1'b0;

  endtask

  // ==================================================
  // MAIN TEST SEQUENCE
  // ==================================================

  // --------------------------------------------------
  // DIRECTED TESTING
  // --------------------------------------------------

  task test_case_1_no_forwarding();

    $write("Running Directed Test Case 1...\t");
    tests = 0;

    reset();

    asm(0, "addi x0, x0, 0");
    asm(4, "addi x1, x0, 1");
    asm(8, "addi x2, x0, 2");
    asm(12, "addi x3, x0, 3");
    asm(16, "addi x0, x0, 0");
    asm(20, "addi x0, x0, 0");
    asm(24, "addi x0, x0, 0");
    asm(28, "addi x0, x0, 0");
    asm(32, "addi x0, x0, 0");
    asm(36, "mul x3, x2, x3");
    asm(40, "sw x2, 256(x0)");
    asm(44, "addi x0, x0, 0");
    asm(48, "addi x0, x0, 0");
    asm(52, "addi x0, x0, 0");
    asm(56, "addi x0, x0, 0");
    asm(60, "lw x5, 256(x0)");

    go();

    //    pc  reg_wen  wreg  reg_wdata  mem_wen  wmem  mem_wdata
    check( 0,       0,    0,         0,       0,   'x,        'x);  // addi x0, x0, 0
    check( 4,       1,    1,         1,       0,   'x,        'x);  // addi x1, x0, 1
    check( 8,       1,    2,         2,       0,   'x,        'x);  // addi x2, x0, 2
    check(12,       1,    3,         3,       0,   'x,        'x);  // addi x3, x0, 3
    check(16,       0,    0,         0,       0,   'x,        'x);  // addi x0, x0, 0
    check(20,       0,    0,         0,       0,   'x,        'x);  // addi x0, x0, 0
    check(24,       0,    0,         0,       0,   'x,        'x);  // addi x0, x0, 0
    check(28,       0,    0,         0,       0,   'x,        'x);  // addi x0, x0, 0
    check(32,       0,    0,         0,       0,   'x,        'x);  // addi x0, x0, 0
    check(36,       1,    3,         6,       0,   'x,        'x);  // mul x3, x2, x3
    check(40,       0,   'x,        'x,       1,  256,         2);  // sw x2, 256(x0)
    check(44,       0,    0,         0,       0,   'x,        'x);  // addi x0, x0, 0
    check(48,       0,    0,         0,       0,   'x,        'x);  // addi x0, x0, 0
    check(52,       0,    0,         0,       0,   'x,        'x);  // addi x0, x0, 0
    check(56,       0,    0,         0,       0,   'x,        'x);  // addi x0, x0, 0
    check(60,       1,    5,         2,       0,   'x,        'x);  // lw x5, 256(x0)

    print_pass(tests);

  endtask

  task test_case_2_alu_operations();

    $write("Running Directed Test Case 2...\t");
    tests = 0;

    reset();

    asm(0, "addi x1, x0, 5");
    asm(4, "addi x2, x0, -10");
    asm(8, "addi x0, x0, 0");
    asm(12, "addi x0, x0, 0");
    asm(16, "addi x0, x0, 0");
    asm(20, "addi x0, x0, 0");
    asm(24, "addi x0, x0, 0");
    asm(28, "add x3, x1, x2");
    asm(32, "sub x4, x1, x2");
    asm(36, "and x5, x1, x2");
    asm(40, "or x6, x1, x2");
    asm(44, "xor x7, x1, x2");
    asm(48, "slt x8, x1, x2");
    asm(52, "sltu x9, x1, x2");
    asm(56, "sll x10, x1, x2");
    asm(60, "srl x11, x1, x2");
    asm(64, "sra x12, x1, x2");
    asm(68, "mul x13, x1, x2");

    go();

    //    pc  reg_wen  wreg  reg_wdata  mem_wen  wmem  mem_wdata
    check( 0,       1,    1,         5,       0,   'x,        'x);  // addi x1, x0, 5
    check( 4,       1,    2,       -10,       0,   'x,        'x);  // addi x2, x0, -10
    check( 8,       0,    0,         0,       0,   'x,        'x);  // nop
    check(12,       0,    0,         0,       0,   'x,        'x);  // nop
    check(16,       0,    0,         0,       0,   'x,        'x);  // nop
    check(20,       0,    0,         0,       0,   'x,        'x);  // nop
    check(24,       0,    0,         0,       0,   'x,        'x);  // nop
    check(28,       1,    3,        -5,       0,   'x,        'x);  // add x3, x1, x2
    check(32,       1,    4,        15,       0,   'x,        'x);  // sub x4, x1, x2
    check(36,       1,    5,         4,       0,   'x,        'x);  // and x5, x1, x2
    check(40,       1,    6,        -9,       0,   'x,        'x);  // or x6, x1, x2
    check(44,       1,    7,       -13,       0,   'x,        'x);  // xor x7, x1, x2
    check(48,       1,    8,         0,       0,   'x,        'x);  // slt x8, x1, x2
    check(52,       1,    9,         1,       0,   'x,        'x);  // sltu x9, x1, x2
    check(56,       1,   10,  20971520,       0,   'x,        'x);  // sll x10, x1, x2
    check(60,       1,   11,         0,       0,   'x,        'x);  // srl x11, x1, x2
    check(64,       1,   12,         0,       0,   'x,        'x);  // sra x12, x1, x2
    check(68,       1,   13,       -50,       0,   'x,        'x);  // mul x13, x1, x2

    print_pass(tests);

  endtask

  initial begin

    test_case_1_no_forwarding();
    test_case_2_alu_operations();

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