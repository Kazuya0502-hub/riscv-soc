module imm_gen (
  input  logic [31:0] instr,
  output logic [31:0] ext_imm
);

assign ext_imm = {{20{instr[31]}}, instr[31:20]}; 

endmodule
