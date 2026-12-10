function [rx_valid, rx_error, rx_data] = rx_hamming(header, data)
    rx_data  = uint16(0);
    rx_valid = 0;
    rx_error = 1;

    % handle idle link (15'h0000)
    if header == 0
        rx_error = 0;
        return;
    end

    %  Check Header value  and Header parity
    hdr_data   = bitshift(uint16(header), -4);
    hdr_parity = parityiscorrect(header);

    if (hdr_data == hex2dec('7EB')) && hdr_parity
        %  Check payload parity
        data_parity = parityiscorrect(data);
        if data_parity
            rx_data  = bitshift(uint16(data), -4);
            rx_valid = 1;
            rx_error = 0;
        end
    end
end

function is_ok = parityiscorrect(word15) %check parity
    w = uint16(bitand(uint32(word15), uint32(32767))); % mask to 15 bits 

    p_rx = uint8(bitget(w, 1:4));  
    d    = uint8(bitget(w, 5:15));  

    % recompute parity bits 
    p3_calc = bitxor(bitxor(bitxor(bitxor(bitxor(bitxor(d(1), d(2)), d(3)), d(5)), d(7)), d(8)), d(11));
    p2_calc = bitxor(bitxor(bitxor(bitxor(bitxor(bitxor(d(3), d(4)), d(5)), d(6)), d(8)), d(10)), d(11));
    p1_calc = bitxor(bitxor(bitxor(bitxor(bitxor(bitxor(d(2), d(3)), d(4)), d(5)), d(7)), d(9)), d(10));
    p0_calc = bitxor(bitxor(bitxor(bitxor(bitxor(bitxor(d(1), d(2)), d(3)), d(4)), d(6)), d(8)), d(9));

    % 4-bit syndrome check 
    s0 = bitxor(p0_calc, p_rx(1));
    s1 = bitxor(p1_calc, p_rx(2));
    s2 = bitxor(p2_calc, p_rx(3));
    s3 = bitxor(p3_calc, p_rx(4));

    is_ok = (s0 == 0) && (s1 == 0) && (s2 == 0) && (s3 == 0);
end
