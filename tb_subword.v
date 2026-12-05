// Self-checking testbench for sub-word loads/stores (test_subword.s).
// Loads program_subword.hex over the default program, so it can be run
// alongside tb_full without copying hex files around.
module tb_subword;
  reg clk = 0, rst = 1;
  core dut(.clk(clk), .rst(rst));
  always #5 clk = ~clk;
  integer errors = 0;
  task check; input integer idx; input [31:0] expected; input [8*20-1:0] name;
    begin if (dut.u_dmem.mem[idx] !== expected) begin
      $display("FAIL %0s: mem[%0d] = %h, expected %h", name, idx, dut.u_dmem.mem[idx], expected); errors = errors + 1; end end
  endtask
  initial begin
    #1 $readmemh("program_subword.hex", dut.u_imem.mem);
    #11 rst = 0;
    wait (dut.pc == 32'd180);
    #30;
    check(0,  32'h00000001, "lb_off0");
    check(1,  32'h0000007f, "lb_off1");
    check(2,  32'hffffffff, "lb_off2_sext");
    check(3,  32'hffffff80, "lb_off3_sext");
    check(4,  32'h00000001, "lbu_off0");
    check(5,  32'h0000007f, "lbu_off1");
    check(6,  32'h000000ff, "lbu_off2_zext");
    check(7,  32'h00000080, "lbu_off3_zext");
    check(8,  32'h00007f01, "lh_low");
    check(9,  32'hffff80ff, "lh_high_sext");
    check(10, 32'h00007f01, "lhu_low");
    check(11, 32'h000080ff, "lhu_high_zext");
    check(12, 32'h80ff7f01, "lw");
    check(65, 32'h12efcdab, "sb_all_lanes");
    check(66, 32'h80ffab01, "sb_keeps_others");
    check(67, 32'h80ff4567, "sh_low");
    check(68, 32'h45677f01, "sh_high");
    if (errors == 0) $display("PASS: all 17 checks");
    else $display("FAILED: %0d of 17 checks", errors);
    $finish;
  end
  initial begin #200000; $display("TIMEOUT: halt loop never reached"); $finish; end
endmodule
