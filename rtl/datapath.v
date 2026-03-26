module datapath (
    input wire clk,
    input wire reset
);

    // ─── Program Counter ───────────────────────────────────────
    reg  [31:0] pc;
    wire [31:0] pc_next;
    wire [31:0] pc_plus4;

    assign pc_plus4 = pc + 32'd4;

    always @(posedge clk or posedge reset) begin
        if (reset)
            pc <= 32'b0;
        else
            pc <= pc_next;
    end

    // ─── Instruction Memory ────────────────────────────────────
    wire [31:0] instruction;

    instruction_memory imem (
        .pc(pc),
        .instruction(instruction)
    );

    // ─── Decodare campuri din instructiune ─────────────────────
    wire [6:0] opcode = instruction[6:0];
    wire [4:0] rd     = instruction[11:7];
    wire [2:0] funct3 = instruction[14:12];
    wire [4:0] rs1    = instruction[19:15];
    wire [4:0] rs2    = instruction[24:20];
    wire [6:0] funct7 = instruction[31:25];

    // ─── Control Unit ──────────────────────────────────────────
    wire        reg_write, alu_src, mem_write, mem_read;
    wire        mem_to_reg, branch, jump;
    wire [3:0]  alu_op;

    control_unit cu (
        .opcode(opcode), .funct3(funct3), .funct7(funct7),
        .reg_write(reg_write), .alu_src(alu_src), .alu_op(alu_op),
        .mem_write(mem_write), .mem_read(mem_read),
        .mem_to_reg(mem_to_reg), .branch(branch), .jump(jump)
    );

    // ─── Immediate Generator ───────────────────────────────────
    wire [31:0] imm_ext;

    imm_gen ig (
        .instruction(instruction),
        .imm_ext(imm_ext)
    );

    // ─── Register File ─────────────────────────────────────────
    wire [31:0] read_data1, read_data2;
    wire [31:0] write_back;      // data scrisa inapoi in registru

    register_file rf (
        .clk(clk),
        .write_enable(reg_write),
        .rs1(rs1), .rs2(rs2), .rd(rd),
        .write_data(write_back),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // ─── ALU ───────────────────────────────────────────────────
    wire [31:0] alu_operand_b;
    wire [31:0] alu_result;
    wire        zero;

    // MUX: alu_src=0 → rs2,  alu_src=1 → immediate
    assign alu_operand_b = alu_src ? imm_ext : read_data2;

    alu alu_inst (
        .a(read_data1),
        .b(alu_operand_b),
        .alu_op(alu_op),
        .result(alu_result),
        .zero(zero)
    );

    // ─── Data Memory ───────────────────────────────────────────
    wire [31:0] mem_read_data;

    data_memory dmem (
        .clk(clk),
        .mem_write(mem_write), .mem_read(mem_read),
        .address(alu_result),
        .write_data(read_data2),
        .read_data(mem_read_data)
    );

    // ─── Write Back MUX ────────────────────────────────────────
    // mem_to_reg=0 → rezultat ALU
    // mem_to_reg=1 → data din memorie
    assign write_back = mem_to_reg ? mem_read_data : alu_result;

    // ─── Logica de PC ──────────────────────────────────────────
    wire [31:0] branch_target = pc + imm_ext;
    wire [31:0] jump_target   = pc + imm_ext;

    // Branch se ia daca instructiunea e branch SI ALU a dat zero
    // (pentru BEQ: zero=1 inseamna ca rs1==rs2)
    wire take_branch = branch & zero;

    assign pc_next = jump        ? jump_target   :
                     take_branch ? branch_target :
                                   pc_plus4;

endmodule