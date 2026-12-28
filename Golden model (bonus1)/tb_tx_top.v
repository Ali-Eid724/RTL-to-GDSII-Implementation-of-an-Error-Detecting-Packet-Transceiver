`timescale 1ns/1ps
module tb_tx_top;

    localparam [10:0] HDR_DATA = 11'h7EB;
    localparam integer CLK_PERIOD = 10; 

    reg         clk;
    reg         rst_n;
    reg         Tx_start;
    reg  [10:0] Tx_data;
    wire        Tx_busy;
    wire [14:0] Tx_link_out;

    integer err_cnt;

    // Instantiate TX 
    tx_top #(
        .HDR_DATA (HDR_DATA)
    ) dut (
        .clk         (clk),
        .Rst_n       (rst_n),
        .tx_start    (Tx_start),
        .TX_Data     (Tx_data),
        .tx_busy     (Tx_busy),
        .TX_link_out (Tx_link_out)
    );

    // Clock generation
    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD / 2) clk = ~clk;
    end

    // Golden Hamming (15,11) encoder
    function [14:0] calc_hamming15_11;
        input [10:0] d;
        reg p3, p2, p1, p0;
        begin
            p3 = d[0] ^ d[1] ^ d[2] ^ d[4] ^ d[6] ^ d[7] ^ d[10];
            p2 = d[2] ^ d[3] ^ d[4] ^ d[5] ^ d[7] ^ d[9] ^ d[10];
            p1 = d[1] ^ d[2] ^ d[3] ^ d[4] ^ d[6] ^ d[8] ^ d[9];
            p0 = d[0] ^ d[1] ^ d[2] ^ d[3] ^ d[5] ^ d[7] ^ d[8];
            calc_hamming15_11 = {d, p3, p2, p1, p0};
        end
    endfunction

    // Golden RX syndrome checker
    function [3:0] calc_syndrome;
        input [14:0] cw;
        reg [10:0] d;
        reg [3:0]  rx_p;
        reg [3:0]  exp_p;
        reg [14:0] exp_cw;
        begin
            d      = cw[14:4];
            rx_p   = cw[3:0];
            exp_cw = calc_hamming15_11(d);
            exp_p  = exp_cw[3:0];
            calc_syndrome = exp_p ^ rx_p;
        end
    endfunction

   task send_packet_capture;
        input  [10:0] payload_in;
        output [14:0] cap_hdr_cw;
        output [14:0] cap_pay_cw;
        output        busy_during_hdr;
        output        busy_during_pay;
        begin
            @(negedge clk);
            Tx_data  = payload_in;
            Tx_start = 1'b1;

            // Posedge 1: IDLE -> Send_Head
            @(posedge clk);
            Tx_start <= #1 1'b0;
            #1;
            cap_hdr_cw      = Tx_link_out;
            busy_during_hdr = Tx_busy;

            // Posedge 2: Send_Head -> Send_Pay (Payload appears after this edge)
            @(posedge clk);
            #1;
            cap_pay_cw      = Tx_link_out;
            busy_during_pay = Tx_busy;

            // Posedge 3: Send_Pay -> IDLE
            @(posedge clk);
            #1;
            if (Tx_busy !== 1'b0 || Tx_link_out !== 15'h0000) begin
                $display("[FAIL] t=%0t: Expected IDLE (Tx_busy=0, Tx_link_out=0), got busy=%b link=%h",
                         $time, Tx_busy, Tx_link_out);
                err_cnt = err_cnt + 1;
            end
        end
    endtask

    initial begin
        err_cnt  = 0;
        rst_n    = 1'b0;
        Tx_start = 1'b0;
        Tx_data  = 11'd0;

       /* for running the test on eda palyground(VCS and xcelium) to ensure that the result is compatable with questa
        $dumpfile("tb_tx_top.vcd");
        $dumpvars(0, tb_tx_top);*/

        // Reset 
        repeat (2) @(posedge clk);
        #1;
        if (Tx_busy !== 1'b0 || Tx_link_out !== 15'h0000) begin
            $display("[FAIL] t=%0t: Reset failed (Tx_busy=%b, Tx_link_out=%h)",
                     $time, Tx_busy, Tx_link_out);
            err_cnt = err_cnt + 1;
        end

        @(negedge clk);
        rst_n = 1'b1;
        @(posedge clk);

        // Test Case 1: Normal Packet
        begin : tc1_clean
            reg [14:0] hdr_cw, pay_cw;
            reg [14:0] exp_hdr, exp_pay;
            reg        b_hdr, b_pay;

            exp_hdr = calc_hamming15_11(HDR_DATA);
            exp_pay = calc_hamming15_11(11'h3A5);

            send_packet_capture(11'h3A5, hdr_cw, pay_cw, b_hdr, b_pay);

            if (hdr_cw !== exp_hdr || pay_cw !== exp_pay || !b_hdr || !b_pay ||
                calc_syndrome(hdr_cw) !== 4'b0000 || calc_syndrome(pay_cw) !== 4'b0000) begin
                $display("[FAIL] TC1 Clean Packet: hdr=%h (exp %h), pay=%h (exp %h), busy=(%b,%b)",
                         hdr_cw, exp_hdr, pay_cw, exp_pay, b_hdr, b_pay);
                err_cnt = err_cnt + 1;
            end else begin
                $display("[PASS] TC1 Normal clean packet transmission (HDR=%h, PAY=%h)", hdr_cw, pay_cw);
            end
        end

        // Test Case 2: 1-bit error in header 
        begin : tc2_1bit_hdr
            reg [14:0] hdr_cw, pay_cw, inj_hdr;
            reg        b_hdr, b_pay;

            send_packet_capture(11'h15A, hdr_cw, pay_cw, b_hdr, b_pay);
            inj_hdr = hdr_cw ^ (15'h1 << 7); // Flip bit 7 in header codeword

            if (calc_syndrome(inj_hdr) == 4'b0000) begin
                $display("[FAIL] TC2 1-bit header error not detected by syndrome");
                err_cnt = err_cnt + 1;
            end else begin
                $display("[PASS] TC2 1-bit error in header detected (syndrome=%b)", calc_syndrome(inj_hdr));
            end
        end

        // Test Case 3: 1-bit error in payload 
        begin : tc3_1bit_pay
            reg [14:0] hdr_cw, pay_cw, inj_pay;
            reg        b_hdr, b_pay;

            send_packet_capture(11'h5C3, hdr_cw, pay_cw, b_hdr, b_pay);
            inj_pay = pay_cw ^ (15'h1 << 2); // Flip bit 2 in payload codeword

            if (calc_syndrome(inj_pay) == 4'b0000) begin
                $display("[FAIL] TC3 1-bit payload error not detected by syndrome");
                err_cnt = err_cnt + 1;
            end else begin
                $display("[PASS] TC3 1-bit error in payload detected (syndrome=%b)", calc_syndrome(inj_pay));
            end
        end

        // Test Case 4: 2-bit errors in either header or payload
        begin : tc4_2bit_err
            reg [14:0] hdr_cw, pay_cw, inj_hdr_2b, inj_pay_2b;
            reg        b_hdr, b_pay;

            send_packet_capture(11'h2F1, hdr_cw, pay_cw, b_hdr, b_pay);
            inj_hdr_2b = hdr_cw ^ ((15'h1 << 12) | (15'h1 << 3)); // 2-bit flip in header
            inj_pay_2b = pay_cw ^ ((15'h1 << 9)  | (15'h1 << 0)); // 2-bit flip in payload

            if (calc_syndrome(inj_hdr_2b) == 4'b0000 || calc_syndrome(inj_pay_2b) == 4'b0000) begin
                $display("[FAIL] TC4 2-bit error check failed: syn_hdr=%b, syn_pay=%b",
                         calc_syndrome(inj_hdr_2b), calc_syndrome(inj_pay_2b));
                err_cnt = err_cnt + 1;
            end else begin
                $display("[PASS] TC4 2-bit errors in header (syn=%b) and payload (syn=%b) produce non-zero syndrome",
                         calc_syndrome(inj_hdr_2b), calc_syndrome(inj_pay_2b));
            end
        end

        // Test Case 5: Payload data equals header (11'h7EB) 
        begin : tc5_payload_eq_hdr
            reg [14:0] hdr_cw, pay_cw;
            reg [14:0] exp_hdr, exp_pay;
            reg        b_hdr, b_pay;

            exp_hdr = calc_hamming15_11(HDR_DATA);
            exp_pay = calc_hamming15_11(HDR_DATA);

            send_packet_capture(HDR_DATA, hdr_cw, pay_cw, b_hdr, b_pay);

            if (hdr_cw !== exp_hdr || pay_cw !== exp_pay || !b_hdr || !b_pay) begin
                $display("[FAIL] TC5 Payload == Header failed: hdr=%h, pay=%h, busy=(%b,%b)",
                         hdr_cw, pay_cw, b_hdr, b_pay);
                err_cnt = err_cnt + 1;
            end else begin
                $display("[PASS] TC5 Payload equals header (11'h7EB) transmitted cleanly as 2nd word only");
            end
        end

        repeat (2) @(posedge clk);
        if (err_cnt == 0) begin
            $display("ALL TX TEST CASES PASSED WITH 0 ERRORS.");
        end else begin
            $display("TESTBENCH COMPLETED WITH %0d ERROR(S).", err_cnt);
        end

        $finish;
    end
endmodule