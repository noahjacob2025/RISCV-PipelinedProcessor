module PipelinedProcessorDpath (
  input logic clk,
  input logic rst,

  // Memory Interface
  output logic [31:0] imem_addr,
  input logic [31:0] imem_rdata,
  output logic [31:0] dmem_addr,
  output logic [31:0] dmem_wdata,
  input logic [31:0] dmem_rdata,

  // Trace Interface
  output logic [31:0] trace_pc,
  output logic [4:0] trace_wreg,
  output logic [31:0] trace_reg_wdata,
  output logic [31:0] trace_wmem,
  output logic [31:0] trace_mem_wdata,

  // Control Signals
  input logic reg_en_F,
  input logic pc_sel_F,
  input logic reg_en_D,
  input logic rf_wen_W,
  input logic [4:0] rf_waddr_W,
  input logic [1:0] imm_type_D,
  input logic [1:0] op0_byp_sel_D,
  input logic [1:0] op1_byp_sel_D,
  input logic op0_sel_D,
  input logic op1_sel_D,
  input logic jump_type_D,
  input logic reg_en_X,
  input logic [3:0] alu_fn_X,
  input logic reg_en_M,
  input logic wb_sel_M,
  input logic reg_en_W,

  // Status Signals
  output logic [31:0] inst,
  output logic eq_D
);

  // Fetch stage --------------------------------------------------------

  logic [31:0] pc, pc_next;

  Register pc_F (
    .clk(clk),
    .rst(rst),
    .en(reg_en_F),
    .d(pc_next),
    .q(pc)
  );

  logic [31:0] jump_targ, pc_plus4;
  assign pc_plus4 = pc + 32'd4;

  Mux2_32b pc_mux (
    .in0(jump_targ),
    .in1(pc_plus4),
    .sel(pc_sel_F),
    .out(pc_next)
  );

  assign imem_addr = pc;
  assign inst = imem_rdata_to_D;

  logic [31:0] pc_to_D;

  Register pc_FD (
    .clk(clk),
    .rst(rst),
    .en(reg_en_D),
    .d(pc),
    .q(pc_to_D)
  );

  logic [31:0] imem_rdata_to_D;

  Register ir_FD (
    .clk(clk),
    .rst(rst),
    .en(reg_en_D),
    .d(imem_rdata),
    .q(imem_rdata_to_D)
  );

  // Decode stage --------------------------------------------------------

  logic [31:0] rf_rdata0, rf_rdata1;

  logic [4:0] rs1, rs2, rd;
  assign rs1 = inst[19:15];
  assign rs2 = inst[24:20];
  assign rd = inst[11:7];

  RegisterFile_2r1w_32x32b RegisterFile (
    .clk(clk),
    .wen(rf_wen_W),
    .waddr(rf_waddr_W),
    .wdata(wb_in_W),
    .raddr0(rs1),
    .rdata0(rf_rdata0),
    .raddr1(rs2),
    .rdata1(rf_rdata1)
  );

  logic [31:0] imm;

  ImmGen immgen (
    .inst(inst),
    .imm_type(imm_type_D),
    .imm(imm)
  );

  logic [31:0] bypass_from_X, bypass_from_M, bypass_from_W;
  logic [31:0] byp_mux0_out, byp_mux1_out;

  Mux4_32b byp_mux0 (
    .in0(rf_rdata0),
    .in1(bypass_from_X),
    .in2(bypass_from_M),
    .in3(bypass_from_W),
    .sel(op0_byp_sel_D),
    .out(byp_mux0_out)
  );

  Mux4_32b byp_mux1 (
    .in0(rf_rdata1),
    .in1(bypass_from_X),
    .in2(bypass_from_M),
    .in3(bypass_from_W),
    .sel(op1_byp_sel_D),
    .out(byp_mux1_out)
  );

  assign eq_D = (byp_mux0_out == byp_mux1_out);

  logic [31:0] jump_mux_out;

  Mux2_32b jump_mux (
    .in0(byp_mux0_out),
    .in1(pc_to_D),
    .sel(jump_type_D),
    .out(jump_mux_out)
  );

  logic [31:0] jump_sum;

  Adder_32b jump_adder (
    .in0(imm),
    .in1(jump_mux_out),
    .sum(jump_sum)
  );

  assign jump_targ = {jump_sum[31:1], jump_sum[0] & jump_type_D};

  logic [31:0] op0_mux_out, op1_mux_out;

  Mux2_32b op0_mux (
    .in0(pc_to_D),
    .in1(byp_mux0_out),
    .sel(op0_sel_D),
    .out(op0_mux_out)
  );

  Mux2_32b op1_mux (
    .in0(imm),
    .in1(byp_mux1_out),
    .sel(op1_sel_D),
    .out(op1_mux_out)
  );

  logic [31:0] op0, op1;

  Register op0_DX (
    .clk(clk),
    .rst(rst),
    .en(reg_en_X),
    .d(op0_mux_out),
    .q(op0)
  );

  Register op1_DX (
    .clk(clk),
    .rst(rst),
    .en(reg_en_X),
    .d(op1_mux_out),
    .q(op1)
  );

  logic [31:0] sd_in_X;

  Register sd_DX (
    .clk(clk),
    .rst(rst),
    .en(reg_en_X),
    .d(byp_mux1_out),
    .q(sd_in_X)
  );

  logic [31:0] pc_in_X;

  Register pc_D_to_X (
    .clk(clk),
    .rst(rst),
    .en(reg_en_X),
    .d(pc_to_D),
    .q(pc_in_X)
  );

  // Execute stage --------------------------------------------------------

  logic [31:0] alu_out;

  ALU_32b alu (
    .in0(op0),
    .in1(op1),
    .op(alu_fn_X),
    .out(alu_out)
  );

  assign bypass_from_X = alu_out;

  logic [31:0] alu_out_M;

  Register result_XM (
    .clk(clk),
    .rst(rst),
    .en(reg_en_M),
    .d(alu_out),
    .q(alu_out_M)
  );

  Register sd_XM (
    .clk(clk),
    .rst(rst),
    .en(reg_en_M),
    .d(sd_in_X),
    .q(dmem_wdata)
  );

  logic [31:0] pc_in_M;

  Register pc_X_to_M (
    .clk(clk),
    .rst(rst),
    .en(reg_en_M),
    .d(pc_in_X),
    .q(pc_in_M)
  );

  // Memory read/write stage --------------------------------------------------------

  assign dmem_addr = alu_out_M;
  logic [31:0] dmem_addr_in_W;

  Register dmem_addr_M_to_W (
    .clk(clk),
    .rst(rst),
    .en(reg_en_W),
    .d(dmem_addr),
    .q(dmem_addr_in_W)
  );

  logic [31:0] dmem_wdata_in_W;

  Register dmem_wdata_M_to_W (
    .clk(clk),
    .rst(rst),
    .en(reg_en_W),
    .d(dmem_wdata),
    .q(dmem_wdata_in_W)
  );

  logic [31:0] wb_out;

  Mux2_32b wb_mux (
    .in0(alu_out_M),
    .in1(dmem_rdata),
    .sel(wb_sel_M),
    .out(wb_out)
  );

  assign bypass_from_M = wb_out;

  logic [31:0] wb_in_W;

  Register result_MW (
    .clk(clk),
    .rst(rst),
    .en(reg_en_W),
    .d(wb_out),
    .q(wb_in_W)
  );

  logic [31:0] pc_in_W;

  Register pc_M_to_W (
    .clk(clk),
    .rst(rst),
    .en(reg_en_W),
    .d(pc_in_M),
    .q(pc_in_W)
  );

  // Writeback stage --------------------------------------------------------

  assign bypass_from_W = wb_in_W;

  // ===============================
  // Trace output
  // ===============================
  assign trace_pc = pc_in_W;
  assign trace_wreg = rf_waddr_W;
  assign trace_reg_wdata = wb_in_W;
  assign trace_wmem = dmem_addr_in_W;
  assign trace_mem_wdata = dmem_wdata_in_W;

endmodule