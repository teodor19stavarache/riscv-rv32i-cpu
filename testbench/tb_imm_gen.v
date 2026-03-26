`timescale 1ns/1ps

module tb_imm_gen;

    reg  [31:0] instruction;
    wire [31:0] imm_ext;

    imm_gen uut (
        .instruction(instruction),
        .imm_ext(imm_ext)
    );

    task check;
        input [31:0] expected;
        input integer tid;
        input [63:0] name; 
        begin
            #10;
            if (imm_ext === expected)
                $display("TEST %0d PASS | %s imm=%0d (0x%08h)",
                          tid, name, $signed(imm_ext), imm_ext);
            else
                $display("TEST %0d FAIL | %s got=0x%08h expected=0x%08h",
                          tid, name, imm_ext, expected);
        end
    endtask

    initial begin

        // TEST 1: addi x1, x0, 5  →  imm = 5
        // Format I: imm[11:0]=000000000101, rs1=00000, funct3=000, rd=00001, op=0010011
        instruction = 32'b000000000101_00000_000_00001_0010011;
        check(32'd5, 1, "ADDI +5");

        // TEST 2: addi x1, x0, -1  →  imm = -1
        // imm[11:0] = 111111111111
        instruction = 32'b111111111111_00000_000_00001_0010011;
        check(-32'd1, 2, "ADDI -1");

        // TEST 3: addi x1, x0, -2048  →  imm = -2048 (valoarea minima pe 12 biti)
        instruction = 32'b100000000000_00000_000_00001_0010011;
        check(-32'd2048, 3, "ADDI -2048");

        // TEST 4: sw x2, 8(x1)  →  imm = 8
        // Format S: imm[11:5]=0000000, rs2=00010, rs1=00001, funct3=010, imm[4:0]=01000
        instruction = 32'b0000000_00010_00001_010_01000_0100011;
        check(32'd8, 4, "SW +8");

        // TEST 5: sw x2, -4(x1)  →  imm = -4
        // imm[11:5]=1111111, imm[4:0]=11100
        instruction = 32'b1111111_00010_00001_010_11100_0100011;
        check(-32'd4, 5, "SW -4");

        // TEST 6: beq x1, x2, +8  →  imm = 8
        // Format B: imm[12]=0,imm[10:5]=000000,rs2=00010,rs1=00001,
        //           funct3=000,imm[4:1]=0100,imm[11]=0,op=1100011
        instruction = 32'b0_000000_00010_00001_000_0100_0_1100011;
        check(32'd8, 6, "BEQ +8");

        // TEST 7: lui x1, 0x12345  →  imm = 0x12345000
        // Format U: imm[31:12]=00010010001101000101
        instruction = 32'b00010010001101000101_00001_0110111;
        check(32'h12345000, 7, "LUI 0x12345");

        // TEST 8: jal x1, +4  →  imm = 4
        // Format J: imm[20]=0, imm[10:1]=0000000010,
        //           imm[11]=0, imm[19:12]=00000000, rd=00001, op=1101111
        instruction = 32'b0_0000000010_0_00000000_00001_1101111;
        check(32'd4, 8, "JAL +4");

        $display("\nSimulare completa.");
        $finish;
    end

endmodule
