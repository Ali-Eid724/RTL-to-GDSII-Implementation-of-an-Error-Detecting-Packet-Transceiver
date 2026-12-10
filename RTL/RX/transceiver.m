clc; clear;

% inputs 
data_in   = uint16(hex2dec('7EB'));  
err_mask  = uint16(0); 

% TX encoding
[tx_cw, ~, ~] = tx_hamming(data_in);

% Channel error injection
rx_cw = bitxor(tx_cw, err_mask);

% RX error detection
[err_flag, syn, rx_d11, ~] = rx_hamming(rx_cw);

% Display result
fprintf('Data: 0x%03X | TX_CW: 0x%04X | RX_CW: 0x%04X | Syndrome: %s | word_err: %d\n', ...
    rx_d11, tx_cw, rx_cw, dec2bin(syn, 4), err_flag);
