`timescale 1ns/1ps

module tb_instruction_memory;

    reg  [31:0] pc;
    wire [31:0] instruction;

    instruction_memory uut (
        .pc(pc),
        .instruction(instruction)
    );

    // Instructiunile asteptate — trebuie sa corespunda cu test.hex
    reg [31:0] expected [0:3];

    integer i;
    initial begin
        $dumpfile("tb_instruction_memory.vcd");
        $dumpvars(0, tb_instruction_memory);

        expected[0] = 32'h00500093;
        expected[1] = 32'h00A00113;
        expected[2] = 32'h002081B3;
        expected[3] = 32'h00000013;

        for (i = 0; i < 4; i = i + 1) begin
            pc = i * 4;   // 0x00, 0x04, 0x08, 0x0C
            #10;
            if (instruction === expected[i])
                $display("TEST %0d PASS | PC=0x%02h instruction=0x%08h", i+1, pc, instruction);
            else
                $display("TEST %0d FAIL | PC=0x%02h got=0x%08h expected=0x%08h",
                          i+1, pc, instruction, expected[i]);
        end

        $display("\nSimulare completa.");
        $finish;
    end

endmodule
