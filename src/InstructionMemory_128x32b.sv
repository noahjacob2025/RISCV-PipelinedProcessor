module InstructionMemory
(
  input  logic [31:0] imem_addr,
  output logic [31:0] imem_rdata
);

  // Instruction memory consisting of 128 rows of 32b words
  logic [31:0] mem[0:127];

  logic [6:0] addr_idx;
  assign addr_idx = imem_addr[8:2];

  // Write test program
  initial begin
    $readmemh("../assembler/program.hex", mem);
  end

  // Combinational instruction read
  always_comb begin
    if ((imem_addr[31:9] == 0) && (imem_addr[1:0] == 0))
      imem_rdata = mem[addr_idx];
    else
      imem_rdata = 32'h00000013; // nop (addi x0, x0, 0)
  end

endmodule