module ALU_32b
(
  input logic [31:0] in0,
  input logic [31:0] in1,
  input logic [3:0] op,
  output logic [31:0] out
);

  logic [31:0] add_result;
  assign add_result = in0 + in1;

  logic [31:0] sub_result;
  assign sub_result = in0 - in1;

  logic [31:0] and_result;
  assign and_result = in0 & in1;

  logic [31:0] or_result;
  assign or_result = in0 | in1;

  logic [31:0] xor_result;
  assign xor_result = in0 ^ in1;

  logic [31:0] slt_result;
  assign slt_result = {31'b0, ($signed(in0) < $signed(in1))};

  logic [31:0] sltu_result;
  assign sltu_result = {31'b0, (in0 < in1)};

  logic [31:0] sll_result;
  assign sll_result = in0 << in1[4:0];

  logic [31:0] srl_result;
  assign srl_result = in0 >> in1[4:0];

  logic [31:0] sra_result;
  assign sra_result = $signed(in0) >>> in1[4:0];

  logic [31:0] mul_result;
  assign mul_result = in0 * in1;

  logic [31:0] pass_b_result;
  assign pass_b_result = in1;

  logic [31:0] plus_4;
  assign plus_4 = in0 + 32'd4;

  always_comb begin
    case (op)
      4'b0000 : out = add_result;
      4'b0001 : out = sub_result;
      4'b0010 : out = and_result;
      4'b0011 : out = or_result;
      4'b0100 : out = xor_result;
      4'b0101 : out = slt_result;
      4'b0110 : out = sltu_result;
      4'b0111 : out = sll_result;
      4'b1000 : out = srl_result;
      4'b1001 : out = sra_result;
      4'b1010 : out = mul_result;
      4'b1011 : out = pass_b_result;
      4'b1100 : out = plus_4;
      default : out = 32'd0;
    endcase
  end

endmodule