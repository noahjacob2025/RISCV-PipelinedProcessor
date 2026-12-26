module DataMemory
(
  input  logic        clk,
  input  logic        dmem_read,
  input  logic        dmem_write,
  input  logic [31:0] dmem_addr,
  input  logic [31:0] dmem_wdata,
  output logic [31:0] dmem_rdata
);

  // Data memory consisting of 256 rows of 32b words
  logic [31:0] mem[0:255];

  logic [7:0] addr_idx;
  assign addr_idx = dmem_addr[9:2];

  // Synchronous write to memory
  always_ff @(posedge clk) begin
    if (dmem_write && (dmem_addr[31:10] == 0) && (dmem_addr[1:0] == 0)) begin
      mem[addr_idx] <= dmem_wdata;
    end
  end

  // Combinational read from memory
  always_comb begin
    if (dmem_read && (dmem_addr[31:10] == 0) && (dmem_addr[1:0] == 0)) begin
      dmem_rdata = mem[addr_idx];
    end else begin
      dmem_rdata = 32'b0;
    end
  end

endmodule