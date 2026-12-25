module RegisterFile_2r1w_32x32b
(
  input logic clk,
  input logic wen,
  input logic [4:0] waddr,
  input logic [31:0] wdata,
  input logic [4:0] raddr0,
  output logic [31:0] rdata0,
  input logic [4:0] raddr1,
  output logic [31:0] rdata1
);

  logic [31:0] m[0:31];

  always_ff @(posedge clk) begin
    if (wen && (waddr != 5'd0))
      m[waddr] <= wdata;
  end

  assign rdata0 = (raddr0 == 5'd0) ? 32'd0 : m[raddr0];
  assign rdata1 = (raddr1 == 5'd0) ? 32'd0 : m[raddr1];
  
endmodule