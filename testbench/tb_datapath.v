`timescale 1ns/1ps

module tb_datapath;

    reg clk, reset;

    datapath dut (
        .clk(clk),
        .reset(reset)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count;
    integer fail_count;

    task check_reg;
        input [4:0]  reg_addr;
        input [31:0] expected;
        input [8*32:1] name;
        begin
            if (dut.rf.registers[reg_addr] === expected) begin
                $display("  PASS | x%0d = %0d (%s)", reg_addr, $signed(expected), name);
                pass_count = pass_count + 1;
            end else begin
                $display("  FAIL | x%0d = %0d, expected %0d (%s)",
                          reg_addr,
                          $signed(dut.rf.registers[reg_addr]),
                          $signed(expected), name);
                fail_count = fail_count + 1;
            end
        end
    endtask

    task check_mem;
        input [31:0] addr;
        input [31:0] expected;
        input [8*32:1] name;
        begin
            if (dut.dmem.mem[addr[9:2]] === expected) begin
                $display("  PASS | mem[%0d] = %0d (%s)", addr, $signed(expected), name);
                pass_count = pass_count + 1;
            end else begin
                $display("  FAIL | mem[%0d] = %0d, expected %0d (%s)",
                          addr,
                          $signed(dut.dmem.mem[addr[9:2]]),
                          $signed(expected), name);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("tb_datapath.vcd");
        $dumpvars(0, tb_datapath);

        pass_count = 0;
        fail_count = 0;

        // Reset
        reset = 1;
        repeat(2) @(posedge clk);
        reset = 0;

        // Run enough cycles for all instructions to complete
        // 14 instructions x 1 cycle each + margin
        repeat(20) @(posedge clk);
        #1;

        // === Verify register values ===
        $display("\n=== Register verification ===");
        check_reg(0,  32'd0,  "x0 hardwired zero");
        check_reg(1,  32'd5,  "addi x1, x0, 5");
        check_reg(2,  32'd10, "addi x2, x0, 10");
        check_reg(3,  32'd15, "add  x3, x1, x2");
        check_reg(4,  32'd5,  "sub  x4, x2, x1");
        check_reg(5,  32'd0,  "and  x5, x1, x2");   // 0101 & 1010 = 0000
        check_reg(6,  32'd15, "or   x6, x1, x2");    // 0101 | 1010 = 1111
        check_reg(7,  32'd15, "lw   x7, 0(x0)");
        check_reg(8,  32'd5,  "lw   x8, 4(x0)");
        check_reg(9,  32'd20, "add  x9, x7, x8");

        // === Verify memory values ===
        $display("\n=== Memory verification ===");
        check_mem(32'd0, 32'd15, "sw x3, 0(x0)");
        check_mem(32'd4, 32'd5,  "sw x4, 4(x0)");

        // === Summary ===
        $display("\n=== Results: %0d PASSED, %0d FAILED ===", pass_count, fail_count);
        if (fail_count == 0)
            $display("All tests passed!");
        else
            $display("Some tests failed — check the output above.");

        $display("\nSimulation complete.");
        $finish;
    end

endmodule
