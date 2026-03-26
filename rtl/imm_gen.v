
module imm_gen (
    input  wire [31:0] instruction,
    output reg  [31:0] imm_ext
);
    wire [6:0] opcode = instruction[6:0];

    localparam OP_I_ARITH = 7'b0010011;
    localparam OP_LOAD    = 7'b0000011;
    localparam OP_STORE   = 7'b0100011;
    localparam OP_BRANCH  = 7'b1100011;
    localparam OP_JAL     = 7'b1101111;
    localparam OP_LUI     = 7'b0110111;
    localparam OP_JALR    = 7'b1100111;

    always @(*) begin
        case (opcode)

            // Format I: imm[11:0] = instruction[31:20]
            OP_I_ARITH,
            OP_LOAD,
            OP_JALR: begin
                imm_ext = {{20{instruction[31]}}, instruction[31:20]};
            end

            // Format S: imm[11:5] = instruction[31:25]
            //           imm[4:0]  = instruction[11:7]
            OP_STORE: begin
                imm_ext = {{20{instruction[31]}},
                            instruction[31:25],
                            instruction[11:7]};
            end

            // Format B: imm[12]   = instruction[31]
            //           imm[10:5] = instruction[30:25]
            //           imm[4:1]  = instruction[11:8]
            //           imm[11]   = instruction[7]
            //           imm[0]    = 0 (mereu aliniat la 2 bytes)
            OP_BRANCH: begin
                imm_ext = {{19{instruction[31]}},
                            instruction[31],
                            instruction[7],
                            instruction[30:25],
                            instruction[11:8],
                            1'b0};
            end

            // Format U: imm[31:12] = instruction[31:12]
            //           imm[11:0]  = 0
            OP_LUI: begin
                imm_ext = {instruction[31:12], 12'b0};
            end

            // Format J: imm[20]    = instruction[31]
            //           imm[10:1]  = instruction[30:21]
            //           imm[11]    = instruction[20]
            //           imm[19:12] = instruction[19:12]
            //           imm[0]     = 0
            OP_JAL: begin
                imm_ext = {{11{instruction[31]}},
                            instruction[31],
                            instruction[19:12],
                            instruction[20],
                            instruction[30:21],
                            1'b0};
            end

            default: imm_ext = 32'b0;
        endcase
    end

endmodule