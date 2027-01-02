module PipelinedProcessorCtrl (
  input logic clk,
  input logic rst,

  // Memory Interface
  output logic imem_val,
  input logic imem_wait,
  output logic dmem_val,
  input logic dmem_wait,
  output logic dmem_type,

  // Trace Interface
  output logic trace_val,
  output logic trace_reg_wen,
  output logic trace_mem_wen,

  // Control Signals
  output logic reg_en_F,
  output logic pc_sel_F,
  output logic reg_en_D,
  output logic rf_wen_W,
  output logic [4:0] rf_waddr_W,
  output logic [1:0] imm_type_D,
  output logic [1:0] op0_byp_sel_D,
  output logic [1:0] op1_byp_sel_D,
  output logic op0_sel_D,
  output logic op1_sel_D,
  output logic jump_type_D,
  output logic reg_en_X,
  output logic [3:0] alu_fn_X,
  output logic reg_en_M,
  output logic wb_sel_M,
  output logic reg_en_W,

  // Status Signals
  input logic [31:0] inst,
  input logic eq_D
);

  // Localparams for pc_sel_F
  localparam JUMP = 1'b0;
  localparam PC_PLUS4 = 1'b1;

  // Localparams for imm_type
  localparam I_TYPE = 2'd0;
  localparam S_TYPE = 2'd1;
  localparam J_TYPE = 2'd2;
  localparam B_TYPE = 2'd3;

  // Localparams for byp_sel_D
  localparam RF_RDATA = 2'd0;
  localparam BYP_FROM_X = 2'd1;
  localparam BYP_FROM_M = 2'd2;
  localparam BYP_FROM_W = 2'd3;

  // Localparams for op0_sel_D
  localparam PC = 1'b0;
  localparam OP0_DATA = 1'b1;

  // Localparams for op1_sel_D
  localparam IMM = 1'b0;
  localparam OP1_DATA = 1'b1;

  // Localparams for jump_type_D
  localparam JALR_JUMP = 1'b0;
  localparam NOT_JALR_JUMP = 1'b1;

  // Localparams for alu_fn_X
  localparam ADD = 4'd0;
  localparam SUB = 4'd1;
  localparam AND = 4'd2;
  localparam OR = 4'd3;
  localparam XOR = 4'd4;
  localparam SLT = 4'd5;
  localparam SLTU = 4'd6;
  localparam SLL = 4'd7;
  localparam SRL = 4'd8;
  localparam SRA = 4'd9;
  localparam MUL = 4'd10;
  localparam PASS_B = 4'd11;
  localparam PLUS_4 = 4'd12;

  // Localparams for wb_sel_M
  localparam ALU = 1'b0;
  localparam MEM = 1'b1;

  // D Stage Control Signals
  logic [3:0] alu_fn_D;
  logic wb_sel_D;
  logic rf_wen_D;
  logic [4:0] rf_waddr_D;
  logic dmem_val_D;
  logic dmem_type_D;

  // X Stage Control Signals
  logic wb_sel_X;
  logic rf_wen_X;
  logic [4:0] rf_waddr_X;
  logic dmem_val_X;
  logic dmem_type_X;

  // M Stage Control Signals
  logic rf_wen_M;
  logic [4:0] rf_waddr_M;

  // W Stage Control Signals
  logic dmem_val_W;
  logic dmem_type_W;

  // Valid Signals
  logic valid_D;
  logic valid_X;
  logic valid_M;
  logic valid_W;

  // Some combinational logic
  logic bne_pc_sel;
  assign bne_pc_sel = eq_D ? PC_PLUS4 : JUMP;

  always_comb begin

    casez (inst)

      // addi
      32'b???????_?????_?????_000_?????_0010011 : begin
        pc_sel_F = PC_PLUS4;
        imm_type_D = I_TYPE;
        op0_byp_sel_D = RF_RDATA;
        op1_byp_sel_D = 'x;
        op0_sel_D = OP0_DATA;
        op1_sel_D = IMM;
        jump_type_D = 'x;
        alu_fn_D = ADD;
        wb_sel_D = ALU;
        rf_wen_D = 1'b1;
        dmem_val_D  = 1'b0;
        dmem_type_D = 1'bx;
      end

      // add
      32'b0000000_?????_?????_000_?????_0110011 : begin
        pc_sel_F = PC_PLUS4;
        imm_type_D = 'x;
        op0_byp_sel_D = RF_RDATA;
        op1_byp_sel_D = RF_RDATA;
        op0_sel_D = OP0_DATA;
        op1_sel_D = OP1_DATA;
        jump_type_D = 'x;
        alu_fn_D = ADD;
        wb_sel_D = ALU;
        rf_wen_D = 1'b1;
        dmem_val_D  = 1'b0;
        dmem_type_D = 1'bx;
      end

      // sub
      32'b0100000_?????_?????_000_?????_0110011 : begin
        pc_sel_F = PC_PLUS4;
        imm_type_D = 'x;
        op0_byp_sel_D = RF_RDATA;
        op1_byp_sel_D = RF_RDATA;
        op0_sel_D = OP0_DATA;
        op1_sel_D = OP1_DATA;
        jump_type_D = 'x;
        alu_fn_D = SUB;
        wb_sel_D = ALU;
        rf_wen_D = 1'b1;
        dmem_val_D  = 1'b0;
        dmem_type_D = 1'bx;
      end

      // and
      32'b0000000_?????_?????_111_?????_0110011 : begin
        pc_sel_F = PC_PLUS4;
        imm_type_D = 'x;
        op0_byp_sel_D = RF_RDATA;
        op1_byp_sel_D = RF_RDATA;
        op0_sel_D = OP0_DATA;
        op1_sel_D = OP1_DATA;
        jump_type_D = 'x;
        alu_fn_D = AND;
        wb_sel_D = ALU;
        rf_wen_D = 1'b1;
        dmem_val_D  = 1'b0;
        dmem_type_D = 1'bx;
      end

      // or
      32'b0000000_?????_?????_110_?????_0110011 : begin
        pc_sel_F = PC_PLUS4;
        imm_type_D = 'x;
        op0_byp_sel_D = RF_RDATA;
        op1_byp_sel_D = RF_RDATA;
        op0_sel_D = OP0_DATA;
        op1_sel_D = OP1_DATA;
        jump_type_D = 'x;
        alu_fn_D = OR;
        wb_sel_D = ALU;
        rf_wen_D = 1'b1;
        dmem_val_D  = 1'b0;
        dmem_type_D = 1'bx;
      end

      // xor
      32'b0000000_?????_?????_100_?????_0110011 : begin
        pc_sel_F = PC_PLUS4;
        imm_type_D = 'x;
        op0_byp_sel_D = RF_RDATA;
        op1_byp_sel_D = RF_RDATA;
        op0_sel_D = OP0_DATA;
        op1_sel_D = OP1_DATA;
        jump_type_D = 'x;
        alu_fn_D = XOR;
        wb_sel_D = ALU;
        rf_wen_D = 1'b1;
        dmem_val_D  = 1'b0;
        dmem_type_D = 1'bx;
      end

      // slt
      32'b0000000_?????_?????_010_?????_0110011 : begin
        pc_sel_F = PC_PLUS4;
        imm_type_D = 'x;
        op0_byp_sel_D = RF_RDATA;
        op1_byp_sel_D = RF_RDATA;
        op0_sel_D = OP0_DATA;
        op1_sel_D = OP1_DATA;
        jump_type_D = 'x;
        alu_fn_D = SLT;
        wb_sel_D = ALU;
        rf_wen_D = 1'b1;
        dmem_val_D  = 1'b0;
        dmem_type_D = 1'bx;
      end

      // sltu
      32'b0000000_?????_?????_011_?????_0110011 : begin
        pc_sel_F = PC_PLUS4;
        imm_type_D = 'x;
        op0_byp_sel_D = RF_RDATA;
        op1_byp_sel_D = RF_RDATA;
        op0_sel_D = OP0_DATA;
        op1_sel_D = OP1_DATA;
        jump_type_D = 'x;
        alu_fn_D = SLTU;
        wb_sel_D = ALU;
        rf_wen_D = 1'b1;
        dmem_val_D  = 1'b0;
        dmem_type_D = 1'bx;
      end

      // sll
      32'b0000000_?????_?????_001_?????_0110011 : begin
        pc_sel_F = PC_PLUS4;
        imm_type_D = 'x;
        op0_byp_sel_D = RF_RDATA;
        op1_byp_sel_D = RF_RDATA;
        op0_sel_D = OP0_DATA;
        op1_sel_D = OP1_DATA;
        jump_type_D = 'x;
        alu_fn_D = SLL;
        wb_sel_D = ALU;
        rf_wen_D = 1'b1;
        dmem_val_D  = 1'b0;
        dmem_type_D = 1'bx;
      end

      // srl
      32'b0000000_?????_?????_101_?????_0110011 : begin
        pc_sel_F = PC_PLUS4;
        imm_type_D = 'x;
        op0_byp_sel_D = RF_RDATA;
        op1_byp_sel_D = RF_RDATA;
        op0_sel_D = OP0_DATA;
        op1_sel_D = OP1_DATA;
        jump_type_D = 'x;
        alu_fn_D = SRL;
        wb_sel_D = ALU;
        rf_wen_D = 1'b1;
        dmem_val_D  = 1'b0;
        dmem_type_D = 1'bx;
      end

      // sra
      32'b0100000_?????_?????_101_?????_0110011 : begin
        pc_sel_F = PC_PLUS4;
        imm_type_D = 'x;
        op0_byp_sel_D = RF_RDATA;
        op1_byp_sel_D = RF_RDATA;
        op0_sel_D = OP0_DATA;
        op1_sel_D = OP1_DATA;
        jump_type_D = 'x;
        alu_fn_D = SRA;
        wb_sel_D = ALU;
        rf_wen_D = 1'b1;
        dmem_val_D  = 1'b0;
        dmem_type_D = 1'bx;
      end

      // mul
      32'b0000001_?????_?????_000_?????_0110011 : begin
        pc_sel_F = PC_PLUS4;
        imm_type_D = 'x;
        op0_byp_sel_D = RF_RDATA;
        op1_byp_sel_D = RF_RDATA;
        op0_sel_D = OP0_DATA;
        op1_sel_D = OP1_DATA;
        jump_type_D = 'x;
        alu_fn_D = MUL;
        wb_sel_D = ALU;
        rf_wen_D = 1'b1;
        dmem_val_D  = 1'b0;
        dmem_type_D = 1'bx;
      end

      // lw
      32'b???????_?????_?????_010_?????_0000011 : begin
        pc_sel_F = PC_PLUS4;
        imm_type_D = I_TYPE;
        op0_byp_sel_D = RF_RDATA;
        op1_byp_sel_D = 'x;
        op0_sel_D = OP0_DATA;
        op1_sel_D = IMM;
        jump_type_D = 'x;
        alu_fn_D = ADD;
        wb_sel_D = MEM;
        rf_wen_D = 1'b1;
        dmem_val_D = 1'b1;
        dmem_type_D = 1'b0;
      end

      // sw
      32'b???????_?????_?????_010_?????_0100011 : begin
        pc_sel_F = PC_PLUS4;
        imm_type_D = S_TYPE;
        op0_byp_sel_D = RF_RDATA;
        op1_byp_sel_D = RF_RDATA;
        op0_sel_D = OP0_DATA;
        op1_sel_D = IMM;
        jump_type_D = 'x;
        alu_fn_D = ADD;
        wb_sel_D = 'x;
        rf_wen_D = 1'b0;
        dmem_val_D = 1'b1;
        dmem_type_D = 1'b1;
      end

      // jal
      32'b???????_?????_?????_???_?????_1101111 : begin
        pc_sel_F = JUMP;
        imm_type_D = J_TYPE;
        op0_byp_sel_D = 'x;
        op1_byp_sel_D = 'x;
        op0_sel_D = PC;
        op1_sel_D = 'x;
        jump_type_D = NOT_JALR_JUMP;
        alu_fn_D = PLUS_4;
        wb_sel_D = ALU;
        rf_wen_D = 1'b1;
        dmem_val_D  = 1'b0;
        dmem_type_D = 1'bx;
      end

      // jalr
      32'b???????_?????_?????_000_?????_1100111 : begin
        pc_sel_F = JUMP;
        imm_type_D = I_TYPE;
        op0_byp_sel_D = RF_RDATA;
        op1_byp_sel_D = 'x;
        op0_sel_D = PC;
        op1_sel_D = 'x;
        jump_type_D = JALR_JUMP;
        alu_fn_D = PLUS_4;
        wb_sel_D = ALU;
        rf_wen_D = 1'b1;
        dmem_val_D = 1'b0;
        dmem_type_D = 'x;
      end

      // bne
      32'b???????_?????_?????_001_?????_1100011 : begin
        pc_sel_F = bne_pc_sel;
        imm_type_D = B_TYPE;
        op0_byp_sel_D = RF_RDATA;
        op1_byp_sel_D = RF_RDATA;
        op0_sel_D = 'x;
        op1_sel_D = 'x;
        jump_type_D = NOT_JALR_JUMP;
        alu_fn_D = 'x;
        wb_sel_D = 'x;
        rf_wen_D = 1'b0;
        dmem_val_D  = 1'b0;
        dmem_type_D = 1'bx;
      end

      default : begin
        pc_sel_F = PC_PLUS4;
        imm_type_D = 'x;
        op0_byp_sel_D = 'x;
        op1_byp_sel_D = 'x;
        op0_sel_D = 'x;
        op1_sel_D = 'x;
        jump_type_D = 'x;
        alu_fn_D = 'x;
        wb_sel_D = 'x;
        rf_wen_D = 1'b0;
        dmem_val_D  = 1'b0;
        dmem_type_D = 1'bx;
      end

    endcase

  end

  assign rf_waddr_D = inst[11:7];

  // Fetch --> Decode --------------------------------------------------------

  Register #(.WIDTH(1)) valid_FD (
  .clk(clk),
  .rst(rst),
  .en(reg_en_D),
  .d(1'b1),
  .q(valid_D)
);


  // Decode --> Execute --------------------------------------------------------

  Register #(.WIDTH(1)) valid_DX (
    .clk(clk),
    .rst(rst),
    .en(reg_en_X),
    .d(valid_D),
    .q(valid_X)
  );
  
  Register #(.WIDTH(4)) alu_fn_DX (
    .clk(clk),
    .rst(rst),
    .en(reg_en_X),
    .d(alu_fn_D),
    .q(alu_fn_X)
  );

  Register #(.WIDTH(1)) wb_sel_DX (
    .clk(clk),
    .rst(rst),
    .en(reg_en_X),
    .d(wb_sel_D),
    .q(wb_sel_X)
  );

  Register #(.WIDTH(1)) rf_wen_DX (
    .clk(clk),
    .rst(rst),
    .en(reg_en_X),
    .d(rf_wen_D),
    .q(rf_wen_X)
  );

  Register #(.WIDTH(5)) rf_waddr_DX (
    .clk(clk),
    .rst(rst),
    .en(reg_en_X),
    .d(rf_waddr_D),
    .q(rf_waddr_X)
  );

  Register #(.WIDTH(1)) dmem_val_DX (
    .clk(clk),
    .rst(rst),
    .en(reg_en_X),
    .d(dmem_val_D),
    .q(dmem_val_X)
  );

  Register #(.WIDTH(1)) dmem_type_DX (
    .clk(clk),
    .rst(rst),
    .en(reg_en_X),
    .d(dmem_type_D),
    .q(dmem_type_X)
  );

  // Execute -> Memory --------------------------------------------------------

  Register #(.WIDTH(1)) valid_XM (
    .clk(clk),
    .rst(rst),
    .en(reg_en_M),
    .d(valid_X),
    .q(valid_M)
  );

  Register #(.WIDTH(1)) wb_sel_XM (
    .clk(clk),
    .rst(rst),
    .en(reg_en_M),
    .d(wb_sel_X),
    .q(wb_sel_M)
  );

  Register #(.WIDTH(1)) rf_wen_XM (
    .clk(clk),
    .rst(rst),
    .en(reg_en_M),
    .d(rf_wen_X),
    .q(rf_wen_M)
  );

  Register #(.WIDTH(5)) rf_waddr_XM (
    .clk(clk),
    .rst(rst),
    .en(reg_en_M),
    .d(rf_waddr_X),
    .q(rf_waddr_M)
  );

  Register #(.WIDTH(1)) dmem_val_XM (
    .clk(clk),
    .rst(rst),
    .en(reg_en_M),
    .d(dmem_val_X),
    .q(dmem_val)
  );

  Register #(.WIDTH(1)) dmem_type_XM (
    .clk(clk),
    .rst(rst),
    .en(reg_en_M),
    .d(dmem_type_X),
    .q(dmem_type)
  );

  // Memory -> Writeback --------------------------------------------------------

  Register #(.WIDTH(1)) valid_MW (
    .clk(clk),
    .rst(rst),
    .en(reg_en_W),
    .d(valid_M),
    .q(valid_W)
  );
  
  Register #(.WIDTH(1)) rf_wen_MW (
    .clk(clk),
    .rst(rst),
    .en(reg_en_W),
    .d(rf_wen_M),
    .q(rf_wen_W)
  );

  Register #(.WIDTH(5)) rf_waddr_MW (
    .clk(clk),
    .rst(rst),
    .en(reg_en_W),
    .d(rf_waddr_M),
    .q(rf_waddr_W)
  );

  Register #(.WIDTH(1)) dmem_val_MW (
    .clk(clk),
    .rst(rst),
    .en(reg_en_W),
    .d(dmem_val),
    .q(dmem_val_W)
  );

  Register #(.WIDTH(1)) dmem_type_MW (
    .clk(clk),
    .rst(rst),
    .en(reg_en_W),
    .d(dmem_type),
    .q(dmem_type_W)
  );

  assign imem_val = 1'b1;

  // Simplified pipeline advancement (no stalls yet)
  assign reg_en_F = 1'b1;
  assign reg_en_D = 1'b1;
  assign reg_en_X = 1'b1;
  assign reg_en_M = 1'b1;
  assign reg_en_W = 1'b1;

  // Trace Output
  assign trace_val = valid_W;
  assign trace_reg_wen = valid_W && rf_wen_W && (rf_waddr_W != 5'd0);
  assign trace_mem_wen = valid_W && dmem_val_W && dmem_type_W;

endmodule