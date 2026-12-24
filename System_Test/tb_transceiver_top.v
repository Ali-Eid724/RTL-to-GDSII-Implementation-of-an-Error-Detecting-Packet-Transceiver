`timescale 1ns/1ps

module tb_transceiver_top;

    reg clk, rst_n;
    reg Tx_start;
    reg [10:0] Tx_data;

    wire Tx_busy;
    wire [14:0] Tx_link_out;
    wire [14:0] Rx_link_in;
    wire [10:0] Rx_data;
    wire Rx_valid, Rx_error;

    reg [14:0] header_error;
    reg [14:0] payload_error;
    reg phase;
    integer errors;

    // Clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Select the error mask for the header or payload word.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            phase <= 0;
        else if (Tx_busy)
            phase <= ~phase;
        else
            phase <= 0;
    end

    assign Rx_link_in = Tx_link_out ^
                        (Tx_busy ? (phase ? payload_error : header_error) : 15'h0000);

    // Transceiver under test
    transceiver_top dut (
        .clk(clk),
        .rst_n(rst_n),
        .Tx_start(Tx_start),
        .Tx_data(Tx_data),
        .Tx_busy(Tx_busy),
        .Tx_link_out(Tx_link_out),
        .Rx_link_in(Rx_link_in),
        .Rx_data(Rx_data),
        .Rx_valid(Rx_valid),
        .Rx_error(Rx_error)
    );

    // Hamming encoder used to check the TX output.
    function [14:0] encode;
        input [10:0] d;
        reg p3, p2, p1, p0;
        begin
            p3 = d[0] ^ d[1] ^ d[2] ^ d[4] ^ d[6] ^ d[7] ^ d[10];
            p2 = d[2] ^ d[3] ^ d[4] ^ d[5] ^ d[7] ^ d[9] ^ d[10];
            p1 = d[1] ^ d[2] ^ d[3] ^ d[4] ^ d[6] ^ d[8] ^ d[9];
            p0 = d[0] ^ d[1] ^ d[2] ^ d[3] ^ d[5] ^ d[7] ^ d[8];
            encode = {d, p3, p2, p1, p0};
        end
    endfunction

    // Send one packet and check the header, payload, and idle cycles.
    task test_packet;
        input [8*48-1:0] test_name;
        input [10:0] data;
        input [14:0] header_mask;
        input [14:0] payload_mask;
        input expected_header_valid;
        input expected_header_error;
        input expected_payload_valid;
        input expected_payload_error;
        input [10:0] expected_data;
        reg failed;
        begin
            failed = 0;

            @(negedge clk);
            Tx_data = data;
            header_error = header_mask;
            payload_error = payload_mask;
            Tx_start = 1;

            // Header word
            @(posedge clk);
            #1 Tx_start = 0;
        if (Tx_busy !== 1'b1 || Tx_link_out !== encode(11'h7EB) || Rx_valid !== expected_header_valid || Rx_error !== expected_header_error)
                failed = 1;

            // Payload word
            @(posedge clk);
            #1;
        if (Tx_busy !== 1'b1 || Tx_link_out !== encode(data) || Rx_valid !== expected_payload_valid || Rx_error !== expected_payload_error ||
                Rx_data !== expected_data)
                failed = 1;

            // Return to idle
            @(posedge clk);
            #1;
            if (Tx_busy !== 1'b0 || Tx_link_out !== 15'h0000)
                failed = 1;
                header_error = 0;
                payload_error = 0;

            if (failed)
                $display("[FAIL] %0s", test_name);
            else
                $display("[PASS] %0s", test_name);

            if (failed)
                errors = errors + 1;
        end
    endtask

    initial begin
        rst_n = 0;
        Tx_start = 0;
        Tx_data = 0;
        header_error = 0;
        payload_error = 0;
        errors = 0;

        // Reset
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1;

        // Required PDF test cases
        test_packet("Normal clean packet", 11'h345,
                    15'h0000, 15'h0000,
                    1, 0, 1, 0, 11'h345);

        test_packet("One-bit error in header", 11'h123,
                    15'h0001, 15'h0000,
                    0, 1, 0, 1, 11'h000);

        test_packet("One-bit error in payload", 11'h234,
                    15'h0000, 15'h0001,
                    1, 0, 0, 1, 11'h000);

        test_packet("Two-bit error in header", 11'h156,
                    15'h0003, 15'h0000,
                    0, 1, 0, 1, 11'h000);

        test_packet("Two-bit error in payload", 11'h267,
                    15'h0000, 15'h0003,
                    1, 0, 0, 1, 11'h000);

        test_packet("Payload equals header", 11'h7EB,
                    15'h0000, 15'h0000,
                    1, 0, 1, 0, 11'h7EB);

        $display("----------------------------------------");
        if (errors == 0)
            $display("All test cases passed.");
        else
            $display("%0d test case(s) failed.", errors);

        $finish;
    end

endmodule
