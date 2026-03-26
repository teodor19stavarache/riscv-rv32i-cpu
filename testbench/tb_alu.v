
`timescale 1ns/1ps

module tb_alu;

reg [31:0] a,b;
reg [3:0] alu_op;
wire[31:0] result;
wire zero;

alu uut(
	.a(a),
	.b(b),
	.alu_op(alu_op),
	.result(result),
	.zero(zero)
);


task check;

	input [63:0] expected;
	input [63:0] test_id;

begin

	#10;
	if(result==expected[31:0])
		$display("Test %0d PASS | op=%b a=%0d b=%0d result=%0d",test_id, alu_op,$signed(a),$signed(b),$signed(result));
	else
		$display("Test %0d FAIL | op=%b a=%0d b=%0d result=%0d",test_id, alu_op,$signed(a),$signed(b),$signed(result));
	
end
endtask


initial begin

	$dumpfile("tb_alu.vcd");
	$dumpvars(0,tb_alu);

	// ADD
        a = 32'd15;  b = 32'd10;  alu_op = 4'b0000; check(32'd25, 1);

        // SUB
        a = 32'd15;  b = 32'd10;  alu_op = 4'b0001; check(32'd5, 2);

        // SUB rezultat negativ
        a = 32'd5;   b = 32'd10;  alu_op = 4'b0001; check(-32'd5, 3);

        // AND
        a = 32'hFF00FF00; b = 32'h0F0F0F0F; alu_op = 4'b0010; check(32'h0F000F00, 4);

        // OR
        a = 32'hFF000000; b = 32'h00FF0000; alu_op = 4'b0011; check(32'hFFFF0000, 5);

        // XOR
        a = 32'hFFFFFFFF; b = 32'hFFFFFFFF; alu_op = 4'b0100; check(32'h00000000, 6);

        // SLL
        a = 32'd1; b = 32'd4; alu_op = 4'b0101; check(32'd16, 7);

        // SRL
        a = 32'h80000000; b = 32'd1; alu_op = 4'b0110; check(32'h40000000, 8);

        // SRA ? bitul de semn trebuie pastrat
        a = 32'h80000000; b = 32'd1; alu_op = 4'b0111; check(32'hC0000000, 9);

        // SLT signed
        a = -32'd5; b = 32'd3; alu_op = 4'b1000; check(32'd1, 10);

        // Zero flag
        a = 32'd7; b = 32'd7; alu_op = 4'b0001; // SUB -> 0
        #10;

	if(zero===1'b1)
		$display("TEST 11 PASS | zero flag functioneaza");

	else
		$display("TEST 11 FAIL | zero flag nu functioneaza");
	$display("\nSimulare completa.");
	//$finish;
end
endmodule
