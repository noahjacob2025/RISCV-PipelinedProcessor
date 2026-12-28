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
  output logic dmem_type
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

  // Status signals
  logic [31:0] inst;
  logic eq_D;

  PipelinedProcessorDpath datapath (
    .*
  );

  PipelinedProcessorCtrl control (
    .*
  );

endmodule