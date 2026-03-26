
module data_memory (
    input  wire        clk,
    input  wire        mem_write,    // 1 = scriem (sw)
    input  wire        mem_read,     // 1 = citim  (lw)
    input  wire [31:0] address,      // adresa calculata de ALU
    input  wire [31:0] write_data,   // data de scris (din rs2)
    output wire [31:0] read_data     // data citita (spre rd)
);
    // 256 de locatii x 32 biti = 1KB de RAM
    reg [31:0] mem [0:255];

    integer i;
    initial begin
        for (i = 0; i < 256; i = i + 1)
            mem[i] = 32'b0;
    end

    // Scriere sincrona
    always @(posedge clk) begin
        if (mem_write)
            mem[address[9:2]] <= write_data;
            // address[9:2] — ignoram ultimii 2 biti, adresare pe cuvinte
    end

    // Citire asincrona
    assign read_data = mem_read ? mem[address[9:2]] : 32'b0;

endmodule