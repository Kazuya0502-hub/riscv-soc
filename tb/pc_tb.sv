`timescale 1ns / 1ps

module pc_tb;
  logic        clk = 0;
  logic        rst;
  logic [31:0] pc_out;

  int fail_count = 0;

  pc dut(.*);

  always #5 clk = ~clk;

  task automatic check(
    input string name,
    input logic [31:0] exp
  );
    @(posedge clk);
    #1
    if (pc_out==exp)
      $display("[PASS] %s pc=%h", name, pc_out);
    else begin
      $display("[FAIL] %s, exp=%h pc=%h", name, exp, pc_out);
      fail_count++;
    end
  endtask

  initial begin
    rst=1;
    check("reset", 32'd0);

    @(negedge clk);
    rst=0;
    check("step1", 32'd4);
    check("step2", 32'd8);
    check("step3", 32'd12);

    if (fail_count == 0)
      $display("ALL PASSED");
    else
      $display("%0d FAILED", fail_count);
    $finish;
  end
endmodule