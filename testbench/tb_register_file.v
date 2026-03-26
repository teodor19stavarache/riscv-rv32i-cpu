`timescale 1ns/1ps


module tb_register_file;

	reg clk,write_enable;
	reg [4:0] rs1,rs2,rd;
	reg [31:0] write_data;
	wire[31:0] read_data1,read_data2;


register_file uut(
	.clk(clk),
	.write_enable(write_enable),
	.rs1(rs1),
	.rs2(rs2),
	.rd(rd),
	.write_data(write_data),
	.read_data1(read_data1),
	.read_data2(read_data2)
);

//Aici s-a initializat un semnal clk cu perioada 10ns
initial clk=0;
always #5 clk=~clk;


task check_read;
	input [31:0] expected1,expected2;
	input integer test_id;

begin
#1;
if(read_data1===expected1 && read_data2===expected2)
	$display("Test %0d PASS | rd1=%0d rd2=%0d",test_id,read_data1,read_data2);
else
	$display("Test %0d FAIL| rd1=%0d rd2=%0d",test_id,read_data1,read_data2);
end
endtask



initial begin
	$dumpfile("tb_register_file.vcd");
	$dumpvars(0,tb_register_file);
	
	write_enable=0;
	rs1=0; rs2=0; rd=0; write_data=0;

	write_enable = 1; rd = 5'd0; write_data = 32'hDEADBEEF;
        @(posedge clk); #1;
        rs1 = 5'd0; rs2 = 5'd0;
        check_read(32'h0, 32'h0, 1);

	write_enable = 1; rd = 5'd1; write_data = 32'd42;
        @(posedge clk); #1;
        rs1 = 5'd1; rs2 = 5'd0;
        check_read(32'd42, 32'd0, 2);

        // TEST 3: scriem in x2, citim x1 si x2 simultan
        write_enable = 1; rd = 5'd2; write_data = 32'd100;
        @(posedge clk); #1;
        rs1 = 5'd1; rs2 = 5'd2;
        check_read(32'd42, 32'd100, 3);

        // TEST 4: write_enable = 0, valoarea nu se schimba
        write_enable = 0; rd = 5'd1; write_data = 32'd999;
        @(posedge clk); #1;
        rs1 = 5'd1;
        check_read(32'd42, 32'd100, 4);

        // TEST 5: suprascrierea unui registru
        write_enable = 1; rd = 5'd1; write_data = 32'd77;
        @(posedge clk); #1;
        rs1 = 5'd1;
        check_read(32'd77, 32'd100, 5);

        $display("\nSimulare completa.");
        $finish;

end


endmodule
