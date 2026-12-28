`timescale 1ns/1ps
// Unit testbench for the receiver (rx_top)
module RX_tb;

    reg         clk, rst_n;
    reg  [14:0] rx_link_in;
    wire        rx_valid, rx_error;
    wire [10:0] rx_data;
    integer     errors;

    rx_top dut (.rx_link_in(rx_link_in), .clk(clk), .rst_n(rst_n),
                .rx_valid(rx_valid), .rx_error(rx_error), .rx_data(rx_data));

    initial clk = 0;
    always #5 clk = ~clk;

    // Reference encoder {data, P3, P2, P1, P0}
    function [14:0] encode;
        input [10:0] d;
        reg p3, p2, p1, p0;
        begin
            p3 = d[0]^d[1]^d[2]^d[4]^d[6]^d[7]^d[10];
            p2 = d[2]^d[3]^d[4]^d[5]^d[7]^d[9]^d[10];
            p1 = d[1]^d[2]^d[3]^d[4]^d[6]^d[8]^d[9];
            p0 = d[0]^d[1]^d[2]^d[3]^d[5]^d[7]^d[8];
            encode = {d, p3, p2, p1, p0};
        end
    endfunction

    // Drive one word and check the combinational outputs in the same cycle
    task send;
        input [14:0] word;
        input        exp_valid, exp_error;
        input [10:0] exp_data;
        begin
            @(negedge clk);
            rx_link_in = word;
            #1;
            if (rx_valid !== exp_valid || rx_error !== exp_error || rx_data !== exp_data) begin
                errors = errors + 1;
                $display("  mismatch: word=%h valid=%b error=%b data=%h",
                         word, rx_valid, rx_error, rx_data);
            end
        end
    endtask

    task show_result;
        input [8*40-1:0] name;
        input integer    prev;
        begin
            if (errors == prev) $display("[PASS] %0s", name);
            else                  $display("[FAIL] %0s", name);
        end
    endtask

    reg [14:0] hdr;
    integer e;

    initial begin
        errors = 0; rx_link_in = 15'h0000; rst_n = 0;
        hdr = encode(11'h7EB);
        repeat (2) @(negedge clk);
        rst_n = 1;

        e = errors; send(15'h0000, 0, 0, 0);                    show_result("Idle link", e);
        e = errors; send(hdr, 1, 0, 0);
                    send(encode(11'h345), 1, 0, 11'h345);
                    send(15'h0000, 0, 0, 0);                    show_result("Clean packet", e);
        e = errors; send(hdr ^ 15'h0001, 0, 1, 0);
                    send(15'h0000, 0, 0, 0);                    show_result("1-bit error in header", e);
        e = errors; send(hdr, 1, 0, 0);
                    send(encode(11'h234) ^ 15'h0001, 0, 1, 0);
                    send(15'h0000, 0, 0, 0);                    show_result("1-bit error in payload", e);
        e = errors; send(hdr ^ 15'h0003, 0, 1, 0);
                    send(15'h0000, 0, 0, 0);                    show_result("2-bit error in header", e);
        e = errors; send(hdr, 1, 0, 0);
                    send(encode(11'h267) ^ 15'h0003, 0, 1, 0);
                    send(15'h0000, 0, 0, 0);                    show_result("2-bit error in payload", e);
        e = errors; send(hdr, 1, 0, 0);
                    send(hdr, 1, 0, 11'h7EB);
                    send(15'h0000, 0, 0, 0);                    show_result("Payload equals header", e);

        $display("----------------------------------------");
        if (errors == 0) $display("All RX test cases passed.");
        else             $display("%0d RX check(s) failed.", errors);
        $finish;
    end
endmodule

