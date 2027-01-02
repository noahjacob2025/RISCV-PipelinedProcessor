module PipelinedProcessor (
  input logic clk,
  input logic rst,

  // Instruction memory interface
  output logic [31:0] imem_addr,
  input logic [31:0] imem_rdata,

  // Data memory interface
  output logic [31:0] dmem_addr,
  output logic [31:0] dmem_wdata,
  input logic [31:0] dmem_rdata,
  output logic dmem_val,
  output logic dmem_type,

  // Trace Interface
  output logic trace_val,
  output logic [31:0] trace_pc,
  output logic trace_reg_wen,
  output logic [4:0] trace_wreg,
  output logic [31:0] trace_reg_wdata,
  output logic trace_mem_wen,
  output logic [31:0] trace_wmem,
  output logic [31:0] trace_mem_wdata
);

  // Control signals
  logic reg_en_F;
  logic pc_sel_F;
  logic reg_en_D;
  logic rf_wen_W;
  logic [4:0] rf_waddr_W;
  logic [1:0] imm_type_D;
  logic [1:0] op0_byp_sel_D;
  logic [1:0] op1_byp_sel_D;
  logic op0_sel_D;
  logic op1_sel_D;
  logic jump_type_D;
  logic reg_en_X;
  logic [3:0] alu_fn_X;
  logic reg_en_M;
  logic wb_sel_M;
  logic reg_en_W;
  logic imem_val;
  logic imem_wait;
  logic dmem_wait;

  // Status signals
  logic [31:0] inst;
  logic eq_D;

  assign imem_wait = 1'b0;
  assign dmem_wait = 1'b0;

  PipelinedProcessorDpath datapath (
    .*
  );

  PipelinedProcessorCtrl control (
    .*
  );

endmodule