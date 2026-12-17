`timescale 1ns / 1ps

module imm_gen_tb;

  logic [11:0] imm;
  logic [31:0] ext_imm;

  int fail_count = 0;

  imm_gen dut (.*);

  task automatic check(
    input string       name,
    input logic [31:0] exp_ext_imm,
    input logic [11:0] in_imm
    );
    imm = in_imm;
    #10;
    if (ext_imm === exp_ext_imm)
      $display("[PASS] %s", name);
    else begin
      $error("[FAIL] %s | got %h (expected %h)", name, ext_imm, exp_ext_imm);
      fail_count++;
    end
  endtask

  initial begin
    check("pos 5",  32'h0000_0005, 12'h005);
    check("neg -1", 32'hffff_ffff, 12'hfff);
    check("min",    32'hffff_f800, 12'h800);
    check("max",    32'h0000_07ff, 12'h7ff);

    if (fail_count == 0)
      $display("ALL PASSED");
    else
      $display("%0d FAILED", fail_count);
    $finish;
  end
endmodule