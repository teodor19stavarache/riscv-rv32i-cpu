
`timescale 1ns/1ps

module tb_control_unit;

    reg  [6:0] opcode;
    reg  [2:0] funct3;
    reg  [6:0] funct7;

    wire       reg_write, alu_src, mem_write, mem_read, mem_to_reg, branch, jump;
    wire [3:0] alu_op;

    control_unit uut (
        .opcode(opcode), .funct3(funct3), .funct7(funct7),
        .reg_write(reg_write), .alu_src(alu_src), .alu_op(alu_op),
        .mem_write(mem_write), .mem_read(mem_read),
        .mem_to_reg(mem_to_reg), .branch(branch), .jump(jump)
    );

    task check;
        input exp_rw, exp_as, exp_mw, exp_mr, exp_m2r, exp_br, exp_jmp;
        input [3:0] exp_aop;
        input integer tid;
        begin
            #10;
            if (reg_write==exp_rw && alu_src==exp_as && alu_op==exp_aop &&
                mem_write==exp_mw && mem_read==exp_mr && mem_to_reg==exp_m2r &&
                branch==exp_br && jump==exp_jmp)
                $display("TEST %0d PASS", tid);
            else
                $display("TEST %0d FAIL | rw=%b as=%b aop=%b mw=%b mr=%b m2r=%b br=%b jmp=%b",
                    tid, reg_write, alu_src, alu_op, mem_write, mem_read,
                    mem_to_reg, branch, jump);
        end
    endtask

    initial begin
        // ADD  — R type
        opcode=7'b0110011; funct3=3'b000; funct7=7'b0000000;
        check(1,0,0,0,0,0,0, 4'b0000, 1);

        // SUB  — R type
        opcode=7'b0110011; funct3=3'b000; funct7=7'b0100000;
        check(1,0,0,0,0,0,0, 4'b0001, 2);

        // ADDI — I type
        opcode=7'b0010011; funct3=3'b000; funct7=7'b0000000;
        check(1,1,0,0,0,0,0, 4'b0000, 3);

        // LW   — Load
        opcode=7'b0000011; funct3=3'b010; funct7=7'b0000000;
        check(1,1,0,1,1,0,0, 4'b0000, 4);

        // SW   — Store
        opcode=7'b0100011; funct3=3'b010; funct7=7'b0000000;
        check(0,1,1,0,0,0,0, 4'b0000, 5);

        // BEQ  — Branch
        opcode=7'b1100011; funct3=3'b000; funct7=7'b0000000;
        check(0,0,0,0,0,1,0, 4'b0001, 6);

        // JAL  — Jump
        opcode=7'b1101111; funct3=3'b000; funct7=7'b0000000;
        check(1,0,0,0,0,0,1, 4'b0000, 7);

        $display("\nSimulare completa.");
        $finish;
    end

endmodule