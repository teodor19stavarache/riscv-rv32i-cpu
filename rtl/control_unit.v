module control_unit (
    input  wire [6:0]  opcode,
    input  wire [2:0]  funct3,
    input  wire [6:0]  funct7,

    output reg         reg_write,   // 1 = scriem in rd
    output reg         alu_src,     // 0 = rs2,  1 = immediate
    output reg  [3:0]  alu_op,      // operatia pentru ALU
    output reg         mem_write,   // 1 = scriem in data memory (sw)
    output reg         mem_read,    // 1 = citim din data memory (lw)
    output reg         mem_to_reg,  // 0 = rezultat ALU, 1 = rezultat din memorie
    output reg         branch,      // 1 = posibil branch (decizia o ia ALU cu zero flag)
    output reg         jump         // 1 = jal, salt neconditionat
);

    // Opcode-urile din specificatia RV32I
    localparam OP_R      = 7'b0110011; // add, sub, and, or, xor...
    localparam OP_I_ARITH= 7'b0010011; // addi, andi, ori...
    localparam OP_LOAD   = 7'b0000011; // lw, lh, lb
    localparam OP_STORE  = 7'b0100011; // sw, sh, sb
    localparam OP_BRANCH = 7'b1100011; // beq, bne, blt...
    localparam OP_JAL    = 7'b1101111; // jal
    localparam OP_LUI    = 7'b0110111; // lui

    // Codurile de operatie pentru ALU (aceleasi ca in alu.v)
    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_AND  = 4'b0010;
    localparam ALU_OR   = 4'b0011;
    localparam ALU_XOR  = 4'b0100;
    localparam ALU_SLL  = 4'b0101;
    localparam ALU_SRL  = 4'b0110;
    localparam ALU_SRA  = 4'b0111;
    localparam ALU_SLT  = 4'b1000;
    localparam ALU_SLTU = 4'b1001;

    always @(*) begin
        // Valori default — safe state
        reg_write  = 0;
        alu_src    = 0;
        alu_op     = ALU_ADD;
        mem_write  = 0;
        mem_read   = 0;
        mem_to_reg = 0;
        branch     = 0;
        jump       = 0;

        case (opcode)

            OP_R: begin
                reg_write = 1;
                alu_src   = 0;  // folosim rs2, nu immediate
                case ({funct7, funct3})
                    10'b0000000_000: alu_op = ALU_ADD;
                    10'b0100000_000: alu_op = ALU_SUB;
                    10'b0000000_111: alu_op = ALU_AND;
                    10'b0000000_110: alu_op = ALU_OR;
                    10'b0000000_100: alu_op = ALU_XOR;
                    10'b0000000_001: alu_op = ALU_SLL;
                    10'b0000000_101: alu_op = ALU_SRL;
                    10'b0100000_101: alu_op = ALU_SRA;
                    10'b0000000_010: alu_op = ALU_SLT;
                    10'b0000000_011: alu_op = ALU_SLTU;
                    default:         alu_op = ALU_ADD;
                endcase
            end

            OP_I_ARITH: begin
                reg_write = 1;
                alu_src   = 1;  // folosim immediate
                case (funct3)
                    3'b000: alu_op = ALU_ADD;   // addi
                    3'b111: alu_op = ALU_AND;   // andi
                    3'b110: alu_op = ALU_OR;    // ori
                    3'b100: alu_op = ALU_XOR;   // xori
                    3'b001: alu_op = ALU_SLL;   // slli
                    3'b010: alu_op = ALU_SLT;   // slti
                    3'b011: alu_op = ALU_SLTU;  // sltiu
                    3'b101: alu_op = (funct7[5]) ? ALU_SRA : ALU_SRL; // srli/srai
                    default: alu_op = ALU_ADD;
                endcase
            end

            OP_LOAD: begin
                reg_write  = 1;
                alu_src    = 1;   // adresa = rs1 + imm
                alu_op     = ALU_ADD;
                mem_read   = 1;
                mem_to_reg = 1;   // rezultatul vine din memorie, nu din ALU
            end

            OP_STORE: begin
                alu_src   = 1;    // adresa = rs1 + imm
                alu_op    = ALU_ADD;
                mem_write = 1;
            end

            OP_BRANCH: begin
                alu_src = 0;      // comparam rs1 cu rs2
                branch  = 1;
                case (funct3)
                    3'b000: alu_op = ALU_SUB;   // beq: zero=1 daca egali
                    3'b001: alu_op = ALU_SUB;   // bne: zero=0 daca diferiti
                    3'b100: alu_op = ALU_SLT;   // blt
                    3'b101: alu_op = ALU_SLT;   // bge
                    3'b110: alu_op = ALU_SLTU;  // bltu
                    3'b111: alu_op = ALU_SLTU;  // bgeu
                    default: alu_op = ALU_SUB;
                endcase
            end

            OP_JAL: begin
                reg_write = 1;   // salvam PC+4 in rd
                jump      = 1;
                alu_op    = ALU_ADD;
            end

            OP_LUI: begin
                reg_write = 1;
                alu_src   = 1;
                alu_op    = ALU_ADD; // datapath-ul va pune 0+imm in rd
            end

        endcase
    end

endmodule