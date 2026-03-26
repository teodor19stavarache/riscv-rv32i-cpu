module instruction_memory (
    input  wire [31:0] pc,           // Program Counter — adresa instructiunii
    output wire [31:0] instruction   // Instructiunea de 32 biti returnata
);
    // Memorie de 64 de instructiuni (256 bytes)
    // In realitate ar fi mai mare, dar e suficient pentru teste
    reg [31:0] mem [0:63];

    // Incarcam programul dintr-un fisier hex la simulare
    initial begin
        $readmemh("programs/test.hex", mem);
    end

    // Citire asincrona — instruction apare imediat
    // pc[7:2] — ignoram ultimii 2 biti (adresare pe cuvinte de 4 bytes)
    assign instruction = mem[pc[7:2]];

endmodule
