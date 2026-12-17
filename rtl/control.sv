module control (
  input  logic [6:0] opcode,
  input  logic [2:0] funct3,
  input  logic       funct7_5,
  output logic       reg_write,
  output logic       alu_src,
  output logic [3:0] alu_ctrl
);

  localparam logic [6:0] OP     = 7'b0110011;
  localparam logic [6:0] OP_IMM = 7'b0010011;

  always_comb begin
    alu_ctrl = 4'b0000;

    if (opcode == OP || opcode == OP_IMM) begin
      case (funct3)
        3'b000: alu_ctrl = (opcode == OP && funct7_5) ? 4'b0001 : 4'b0000;
        3'b001: alu_ctrl = 4'b0101;
        3'b010: alu_ctrl = 4'b1000;
        3'b011: alu_ctrl = 4'b1001;
        3'b100: alu_ctrl = 4'b0100;
        3'b101: alu_ctrl = funct7_5 ? 4'b0111 : 4'b0110;
        3'b110: alu_ctrl = 4'b0011;
        3'b111: alu_ctrl = 4'b0010; 
      endcase
    end
  end
  assign reg_write = (opcode == OP || opcode == OP_IMM);
  assign alu_src = (opcode == OP_IMM);
endmodule
