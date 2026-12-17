`timescale 1ns / 1ps

module regfile_tb;

  logic        clk = 0;
  logic        we;
  logic [4:0]  rs1_addr, rs2_addr, rd_addr;
  logic [31:0] rd_data, rs1_data, rs2_data;

  int fail_count = 0;

  regfile dut (.*);

  always #5 clk = ~clk;

  task automatic write_reg(input logic [4:0] addr, input logic [31:0] data);
    @(negedge clk);
    we      = 1;
    rd_addr = addr;
    rd_data = data;
    @(negedge clk);
    we      = 0;
  endtask

  task automatic check_reg(input logic [4:0] addr, input logic [31:0] exp);
    rs1_addr = addr;
    rs2_addr = addr;
    #1;                                  // 読み出しはクロックを待たない
    if (rs1_data !== exp || rs2_data !== exp) begin
      $error("[FAIL] x%0d rs1=%h rs2=%h exp=%h", addr, rs1_data, rs2_data, exp);
      fail_count++;
    end else
      $display("[PASS] x%0d = %h", addr, rs1_data);
  endtask

initial begin
    $dumpfile("regfile_wave.vcd");
    $dumpvars(0, regfile_tb);
    we = 0;

    // 例: x1 に書いて読む
    write_reg(5'd1, 32'h1234_5678);
    check_reg(5'd1, 32'h1234_5678);

    write_reg(5'd0, 32'hFFFF_FFFF);
    check_reg(5'd0, 32'd0);
    // TODO 1: x0 に 32'hFFFF_FFFF を書いても 0 のままか
    // TODO 2: x31 に書いて読めるか
    write_reg(5'd31, 32'hDEAD_5678);
    check_reg(5'd31, 32'hDEAD_5678);
    // TODO 3: we=0 のとき、x1 が書き換わらないか(write_reg は使わず信号を直接操作)
    @(negedge clk);
    we      = 0;
    rd_addr = 5'd1;
    rd_data = 32'hAAAA_AAAA;
    @(negedge clk);
    check_reg(5'd1, 32'h1234_5678);
    if (fail_count == 0) $display("ALL PASSED");
    else                 $display("%0d FAILED", fail_count);
    $finish;
  end

endmodule