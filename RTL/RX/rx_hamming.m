function [word_err, syndrome4, rx_data11, rx_parity4] = rx_hamming(rx_cw15)
  
    cw = uint16(bitand(uint32(rx_cw15), uint32(32767))); 

    % extract received 11-bit data  and 4-bit parity 
    rx_data11 = uint16(bitshift(cw, -4));
    rx_parity4 = uint8(bitand(cw, uint16(15)));

    % recompute parity from received data using TX parity generator
    [~, ~, calc_parity4] = tx_hamming(rx_data11);

    % Syndrome S[3:0] = calc_parity XOR rx_parity
    syndrome4 = bitxor(uint8(calc_parity4), rx_parity4);

   
    if syndrome4 == 0
        word_err = uint8(0);
    else
        word_err = uint8(1);
    end
end