clc;
clear;
HDR_DATA = uint16(hex2dec('7EB'));
NUM_TESTS = 6;

% tests
test_name = {
    'Clean packet';
    '1-bit header error';
    '1-bit payload error';
    '2-bit header error';
    '2-bit payload error';
    'Payload equals header'
};

data_in = uint16([ ...
    hex2dec('345'); ...
    hex2dec('123'); ...
    hex2dec('234'); ...
    hex2dec('156'); ...
    hex2dec('267'); ...
    hex2dec('7EB')  ...
]);

header_mask = uint16([ ...
    hex2dec('0000'); ...
    hex2dec('0001'); ...
    hex2dec('0000'); ...
    hex2dec('0003'); ...
    hex2dec('0000'); ...
    hex2dec('0000')  ...
]);

payload_mask = uint16([ ...
    hex2dec('0000'); ...
    hex2dec('0000'); ...
    hex2dec('0001'); ...
    hex2dec('0000'); ...
    hex2dec('0003'); ...
    hex2dec('0000')  ...
]);

% Encode the fixed header
[tx_header, ~, ~] = tx_hamming(HDR_DATA);

fid = fopen('matlab_vectors.txt', 'w');
if fid == -1
    error('Cannot create matlab_vectors.txt.');
end

fprintf('MATLAB golden-model results:\n');

for k = 1:NUM_TESTS
    % TX: encode the user payload.
    [tx_payload, ~, ~] = tx_hamming(data_in(k));

    % inject errors into header and payload words.
    rx_header  = bitxor(tx_header, header_mask(k));
    rx_payload = bitxor(tx_payload, payload_mask(k));

    % RX: check the two received Hamming words.
    [header_error, ~, header_data, ~] = rx_hamming(rx_header);
    [payload_error, ~, payload_data, ~] = rx_hamming(rx_payload);

    % The receiver accepts a header only when its data field matches 7EB
    header_detected = (header_data == HDR_DATA) && ~header_error;
    expected_header_valid = header_detected;
    expected_header_error = (rx_header ~= 0) && ~header_detected;

    % After a valid header, the next word is treated as payload.
    if header_detected
        expected_payload_valid = ~payload_error;
        expected_payload_error = payload_error;
        if expected_payload_valid
            expected_rx_data = payload_data;
        else
            expected_rx_data = uint16(0);
        end
    else
        % If the header was rejected, the RX remains in header state.
        % Therefore the following word is checked as a possible new header.
        payload_is_header = (payload_data == HDR_DATA) && ~payload_error;
        expected_payload_valid = payload_is_header;
        expected_payload_error = (rx_payload ~= 0) && ~payload_is_header;
        expected_rx_data = uint16(0);
    end

    % Write one row for the testbench to read.
    fprintf(fid, '%03X %04X %04X %X %X %X %X %03X %04X %04X\n', ...
        double(data_in(k)), double(header_mask(k)), double(payload_mask(k)), ...
        double(expected_header_valid), double(expected_header_error), ...
        double(expected_payload_valid), double(expected_payload_error), ...
        double(expected_rx_data), double(tx_header), double(tx_payload));

    fprintf('TC%0d %-24s TX_HDR=%04X TX_PAY=%04X | H(V,E)=(%d,%d) P(V,E)=(%d,%d) RX_DATA=%03X\n', ...
        k, test_name{k}, double(tx_header), double(tx_payload), ...
        double(expected_header_valid), double(expected_header_error), ...
        double(expected_payload_valid), double(expected_payload_error), ...
        double(expected_rx_data));
end

fclose(fid);
fprintf('---------------------------------------------------------------\n');
fprintf('Created matlab_vectors.txt with %d test vectors.\n', NUM_TESTS);
fprintf('this file is input to tb_transceiver_top.v.\n');
