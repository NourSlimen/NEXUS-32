module alu_tb;

    // Inputs
    logic [31:0] A;
    logic [31:0] B;
    logic [3:0]  ALU_CTRL;

    // Outputs
    logic [31:0] RESULT;
    logic        ZERO;
    logic        OVERFLOW;
    integer pass_count = 0;
    integer fail_count = 0;

    // Instantiate the ALU
    alu dut (
        .A(A),
        .B(B),
        .ALU_CTRL(ALU_CTRL),
        .RESULT(RESULT),
        .ZERO(ZERO),
        .OVERFLOW(OVERFLOW)
    );

    task automatic check_result(
        input logic [3:0]  test_ctrl,
        input logic [31:0] test_A,
        input logic [31:0] test_B,
        input logic [31:0] expected_result,
        input logic        expected_overflow
    );

        begin
            ALU_CTRL = test_ctrl;
            A = test_A;
            B = test_B;

            #1;

            if ((RESULT !== expected_result) ||
                (OVERFLOW !== expected_overflow) ||
                (ZERO !== (expected_result == 32'b0))) begin

                fail_count = fail_count + 1;

                $display("FAIL: CTRL=%b A=%h B=%h", test_ctrl, test_A, test_B);
                $display("Expected: RESULT=%h OVERFLOW=%b ZERO=%b",
                         expected_result, expected_overflow,
                         (expected_result == 32'b0));
                $display("Actual:   RESULT=%h OVERFLOW=%b ZERO=%b",
                         RESULT, OVERFLOW, ZERO);

            end else begin
                pass_count = pass_count + 1;
                $display("PASS: CTRL=%b A=%h B=%h RESULT=%h",
                         test_ctrl, test_A, test_B, RESULT);
            end
        end

    endtask

    initial begin

        $display("================================");
        $display("       NEXUS-32 ALU TEST");
        $display("================================");

        // ADD tests
        check_result(4'b0000, 32'd10, 32'd5, 32'd15, 1'b0);
        check_result(4'b0000, 32'd20, 32'd30, 32'd50, 1'b0);

        // SUB tests
        check_result(4'b0001, 32'd10, 32'd5, 32'd5, 1'b0);
        check_result(4'b0001, 32'd5, 32'd10, 32'hFFFFFFFB, 1'b0);

        // AND tests
        check_result(4'b0010, 32'h0000000F, 32'h00000003, 32'h00000003, 1'b0);

        // OR tests
        check_result(4'b0011, 32'h0000000F, 32'h00000030, 32'h0000003F, 1'b0);

        // XOR tests
        check_result(4'b0100, 32'h0000000F, 32'h00000003, 32'h0000000C, 1'b0);

        // SLL test: Shift Left Logical
        check_result(4'b0101, 32'h00000003, 32'd2, 32'h0000000C, 1'b0);

        // SRL test: Shift Right Logical
        check_result(4'b0110, 32'h00000010, 32'd2, 32'h00000004, 1'b0);

        // SRA test: Shift Right Arithmetic
        check_result(4'b0111, 32'h80000000, 32'd1, 32'hC0000000, 1'b0);
        // SLT test: Set Less Than (signed)
        check_result(4'b1000, 32'hFFFFFFFF, 32'd1, 32'd1, 1'b0);

        // SLTU test: Set Less Than Unsigned
        check_result(4'b1001, 32'hFFFFFFFF, 32'd1, 32'd0, 1'b0);

        // Signed ADD overflow tests
        check_result(4'b0000, 32'h7FFFFFFF, 32'd1, 32'h80000000, 1'b1);
        check_result(4'b0000, 32'h80000000, 32'hFFFFFFFF, 32'h7FFFFFFF, 1'b1);

        // Signed SUB overflow tests
        check_result(4'b0001, 32'h7FFFFFFF, 32'hFFFFFFFF, 32'h80000000, 1'b1);
        check_result(4'b0001, 32'h80000000, 32'd1, 32'h7FFFFFFF, 1'b1);

        // ZERO flag tests
        check_result(4'b0000, 32'd0, 32'd0, 32'd0, 1'b0);
        check_result(4'b0010, 32'hAAAAAAAA, 32'h55555555, 32'd0, 1'b0);

        // Invalid opcode test
        check_result(4'b1010, 32'd10, 32'd5, 32'd0, 1'b0);

        $display("================================");
        $display("       TEST SUMMARY");
        $display("================================");

        $display("PASSED: %0d", pass_count);
        $display("FAILED: %0d", fail_count);

        if (fail_count > 0) begin
            $fatal(1, "ALU TEST FAILED");
        end else begin
            $display("ALL TESTS PASSED");
        end

        $display("================================");

        $finish;
    end

endmodule
