
module register_file(
	input wire clk,
	input wire write_enable,
	input wire [4:0] rs1,
	input wire [4:0] rs2,
	input wire [4:0] rd,
	input wire [31:0] write_data,
	output wire [31:0] read_data1,
	output wire [31:0] read_data2
	

);

//Memorie propriu-zisa: 32 registre x 32 bit
	reg [31:0] registers [31:0];
	integer i;

initial begin
	for(i=0;i<32;i=i+1)
		registers[i]=32'b0;
end

//Scriere sincrona pe frontul pozitiv al clk
always@(posedge clk) begin
	if(write_enable && rd!=5'b0)
		registers[rd]<=write_data;
end

assign read_data1=(rs1==5'b0)? 32'b0: registers[rs1];
assign read_data2=(rs2==5'b0)? 32'b0: registers[rs2];




endmodule