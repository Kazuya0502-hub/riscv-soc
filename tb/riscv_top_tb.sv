`timescale 1ns / 1ps

module riscv_top_tb;

  logic clk = 0;
  logic rst;

  riscv_top dut(.*);

  always #5 clk = ~clk;

  initial begin
    $dumpfile("riscv_wave.vcd");
    $dumpvars(0, riscv_top_tb);

    rst = 1;
    @(negedge clk);
    rst = 0;
    repeat (4) @(negedge clk);

    $display("x1=%0d x2=%0d x3=%0d x4=%0d",
              dut.u_regfile.regs[1], dut.u_regfile.regs[2],
              dut.u_regfile.regs[3], dut.u_regfile.regs[4]);
    $finish;
  end 

endmodule