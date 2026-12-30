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

  logic [31:0] regfile[0:31];

  // Write port
  always_ff @(posedge clk) begin
    if (wen && (waddr != 5'd0))
      regfile[waddr] <= wdata;
  end

  always_comb begin

    // Read port 0
    if (raddr0 == 5'd0)
      rdata0 = 32'd0;
    else
      rdata0 = regfile[raddr0];

    // Read port 1
    if (raddr1 == 5'd0)
      rdata1 = 32'd0;
    else
      rdata1 = regfile[raddr1];

  end
  
endmodule