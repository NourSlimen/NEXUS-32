module alu (
    input  logic [31:0] A,
    input  logic [31:0] B,
    input  logic [3:0]  ALU_CTRL,

    output logic [31:0] RESULT,
    output logic        ZERO,
    output logic        OVERFLOW
);

    always_comb begin
        RESULT   = 32'b0;
        ZERO     = 1'b0;
        OVERFLOW = 1'b0;

        case (ALU_CTRL)

            4'b0000: begin
                RESULT = A + B;
                OVERFLOW = (~(A[31] ^ B[31])) & (RESULT[31] ^ A[31]);
            end

            4'b0001: begin
                RESULT = A - B;
                OVERFLOW = (A[31] ^ B[31]) & (RESULT[31] ^ A[31]);
            end

            4'b0010: begin
                RESULT = A & B;
            end

            4'b0011: begin
                RESULT = A | B;
            end

            4'b0100: begin
                RESULT = A ^ B;
            end

            4'b0101: begin
                RESULT = A << B[4:0];
            end

            4'b0110: begin
                RESULT = A >> B[4:0];
            end

            4'b0111: begin
                RESULT = $signed(A) >>> B[4:0];
            end

            4'b1000: begin
                RESULT = ($signed(A) < $signed(B)) ? 32'd1 : 32'd0;
            end

            4'b1001: begin
                RESULT = (A < B) ? 32'd1 : 32'd0;
            end

            default: begin
                RESULT = 32'b0;
                OVERFLOW = 1'b0;
            end

        endcase

        ZERO = (RESULT == 32'b0);
    end

endmodule
