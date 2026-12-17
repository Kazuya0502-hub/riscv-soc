module riscv_top (
  input logic clk,
  input logic rst
);

  logic [31:0] pc_out, instr;
  logic       reg_write, alu_src, zero;
  logic [3:0]  alu_ctrl;
  logic [31:0] rs1_data, rs2_data, imm, alu_b, result;
  
  pc   u_pc   (.clk(clk), .rst(rst), .pc_out(pc_out)); 
  imem u_imem (.addr(pc_out), .instr(instr));

  control u_control (
    .opcode(instr[6:0]), .funct3(instr[14:12]), .funct7_5(instr[30]),
    .reg_write(reg_write), .alu_src(alu_src), .alu_ctrl(alu_ctrl)
  );

  imm_gen u_imm_gen (.instr(instr), .ext_imm(imm));

  regfile u_regfile (
    .clk(clk), .we(reg_write), .rs1_addr(instr[19:15]),
    .rs2_addr(instr[24:20]), .rd_addr(instr[11:7]), .rd_data(result),
    .rs1_data(rs1_data), .rs2_data(rs2_data)
  );

  assign alu_b = alu_src ? imm : rs2_data;

  alu u_alu (
    .a(rs1_data), .b(alu_b), .alu_ctrl(alu_ctrl),
    .result(result), .zero(zero)
  );

endmodule
