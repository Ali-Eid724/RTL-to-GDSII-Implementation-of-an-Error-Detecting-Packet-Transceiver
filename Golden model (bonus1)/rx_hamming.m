function [err_flag, syndrome, rx_data, rx_parity] = rx_hamming(rx_codeword)

% This function detects errors only;

    rx_codeword = uint16(bitand(uint32(rx_codeword), uint32(32767)));

    % Extract received data and parity.
    rx_data   = bitshift(rx_codeword, -4);
    rx_parity = bitand(rx_codeword, uint16(15));

    % Recalculate the expected parity using the project TX encoder.
    [expected_codeword, ~, ~] = tx_hamming(rx_data);
    expected_parity = bitand(expected_codeword, uint16(15));

    % A zero syndrome means that the received word has valid parity.
    syndrome = bitxor(expected_parity, rx_parity);
    err_flag = (syndrome ~= 0);
end
