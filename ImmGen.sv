module ImmGen
(
  input logic [31:0] inst,
  input logic [1:0] imm_type,
  output logic [31:0] imm
);

  always_comb begin
    case (imm_type)
      2'b00   : imm = {{21{inst[31]}}, inst[30:20]};
      2'b01   : imm = {{21{inst[31]}}, inst[30:25], inst[11:7]};
      2'b10   : imm = {{12{inst[31]}}, inst[19:12], inst[20], inst[30:21], 1'b0};
      2'b11   : imm = {{19{inst[31]}}, inst[31], inst[7], inst[30:25], inst[11:8], 1'b0};
      default : imm = 'x;
    endcase
  end

endmodule