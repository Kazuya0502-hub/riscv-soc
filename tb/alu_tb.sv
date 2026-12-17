`timescale 1ns / 1ps

module alu_tb;

// declare signals matching ALU ports
logic [31:0] a;
logic [31:0] b;
logic [3:0]  alu_ctrl;
logic [31:0] result;
logic        zero;

int pass_count = 0;
int fail_count = 0;

// Connet my ALU
alu dut (
  .a        (a),
  .b        (b),
  .alu_ctrl (alu_ctrl),
  .result   (result),
  .zero     (zero)
);

// process of one test
task automatic check(
  input string       test_name,
  input logic [3:0]  ctrl,
  input logic [31:0] in_a,
  input logic [31:0] in_b,
  input logic [31:0] exp_result,
  input logic        exp_zero
);
  begin
    alu_ctrl = ctrl;
    a        = in_a;
    b        = in_b;
    #10;


    if (result === exp_result && zero === exp_zero) begin
      $display("[PASS] %-12s | result = 0x%08h, zero = %b", test_name, result, zero);
      pass_count++;                     // 合格数を1増やす
    end else begin
      // $error はエラーとしてメッセージを表示する
       $error("[FAIL] %-12s | Got: 0x%08h (zero=%b) | Expected: 0x%08h (zero=%b)",
              test_name, result, zero, exp_result, exp_zero);
       fail_count++; 
    end
  end
endtask


initial begin
  $dumpfile("alu_wave.vcd");            // 波形を保存するファイル名
  $dumpvars(0, alu_tb);


  check("ADD_basic", 4'b0000, 32'd10, 32'd5,  32'd15, 1'b0);  // 10+5=15
  check("SUB_zero",  4'b0001, 32'd20, 32'd20, 32'd0,  1'b1);  // 20-20=0 なので zero=1

    check("AND_test",   4'b0010, 32'hFF00_FF00, 32'h0F0F_0F0F, 32'h0F00_0F00, 1'b0);
    // TODO 2: OR   どちらかが1なら1
    check("OR_test",    4'b0011, 32'hFF00_FF00, 32'h0F0F_0F0F, 32'hFF0F_FF0F, 1'b0);
    // TODO 3: SLL  1を左に4ビット → 16 (0x10)
    check("SLL_test",   4'b0101, 32'd1,         32'd4,         32'h0000_0010, 1'b0);
    // TODO 4: SRA  右に4ビット。空いた上位は符号ビット(1)で埋まる
    check("SRA_neg",    4'b0111, 32'h8000_0000, 32'd4,         32'hF800_0000, 1'b0);
    // TODO 5: SLT  符号付き比較。-1 < 1 は真なので 1
    check("SLT_signed", 4'b1000, 32'hFFFF_FFFF, 32'd1,         32'd1,         1'b0);

    // 追加: 残りの3演算
    // XOR  ビットが違うところだけ1
    check("XOR_test",   4'b0100, 32'hFF00_FF00, 32'h0F0F_0F0F, 32'hF00F_F00F, 1'b0);
    // SRL  右に4ビット。空いた上位は0で埋まる(SRAとの違い)
    check("SRL_neg",    4'b0110, 32'h8000_0000, 32'd4,         32'h0800_0000, 1'b0);
    // SLTU 符号なし比較。0xFFFFFFFF は最大値なので 1 より小さくない → 0
    check("SLTU_test",  4'b1001, 32'hFFFF_FFFF, 32'd1,         32'd0,         1'b1);
    $display("-----------------------------------------");
    $display("Summary: %0d PASSED, %0d FAILED", pass_count, fail_count);  // %0d:余分な空白なしの10進数
    $display("-----------------------------------------");
    $finish;                              // シミュレーションを終了
  end  


endmodule