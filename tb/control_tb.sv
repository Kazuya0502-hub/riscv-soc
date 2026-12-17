`timescale 1ns / 1ps

module control_tb;

  logic [6:0] opcode;
  logic [2:0] funct3;
  logic        funct7_5, reg_write, alu_src;
  logic [3:0] alu_ctrl;

  int fail_count=0;

  control dut (.*);

  task automatic check(
    input string      name,
    input logic [6:0] op,
    input logic [2:0] f3,
    input logic       f7,
    input logic       exp_reg_write,
    input logic       exp_alu_src,
    input logic [3:0] exp_alu_ctrl
  );
    opcode = op;
    funct3 = f3;
    funct7_5 = f7;
    #10;
    if (reg_write === exp_reg_write && alu_src === exp_alu_src && alu_ctrl === exp_alu_ctrl)
      $display("[PASS] %s", name);
    else begin
      $error("[FAIL] %s | got %b %b %b", name, reg_write, alu_src, alu_ctrl);
      fail_count++;
    end
  endtask

  initial begin
    check("add",      7'b0110011, 3'b000, 1'b0, 1'b1, 1'b0, 4'b0000);
    check("sub",      7'b0110011, 3'b000, 1'b1, 1'b1, 1'b0, 4'b0001);
    check("addi neg", 7'b0010011, 3'b000, 1'b1, 1'b1, 1'b1, 4'b0000);
    check("and",      7'b0110011, 3'b111, 1'b0, 1'b1, 1'b0, 4'b0010);
    check("srai",     7'b0010011, 3'b101, 1'b1, 1'b1, 1'b1, 4'b0111);
    check("nothing" , 7'b0000000, 3'b000, 1'b0, 1'b0, 1'b0, 4'b0000);
    if (fail_count == 0) $display("ALL PASSED");
    else                 $display("%0d FAILED", fail_count);
    $finish;
  end
endmodule