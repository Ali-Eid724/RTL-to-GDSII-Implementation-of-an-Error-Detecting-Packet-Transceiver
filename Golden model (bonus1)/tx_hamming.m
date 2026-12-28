function [cw_rtl, cw_builtin, parity4] = tx_hamming(data11)
    if isscalar(data11)
        val = uint16(bitand(uint32(data11), uint32(2047))); % 11'h7FF
        msg_msb_first = double(bitget(val, 11:-1:1));
    else
        v = data11(:)';
        assert(numel(v) == 11, 'data11 must be an 11-bit scalar or 11-element vector.');
        msg_msb_first = double(v ~= 0);
        weights = uint16(2.^(10:-1:0));
        val = uint16(sum(uint16(msg_msb_first) .* weights));
    end


    cw_builtin = [];
    if exist('encode', 'file') == 2 || exist('encode', 'builtin') == 5
        try
            cw_builtin = encode(msg_msb_first, 15, 11, 'hamming');
        catch
            cw_builtin = [];
        end
    end

    % Extract data bits in the same LSB-to-MSB order as the RTL equations.
    d = uint8(bitget(val, 1:11));

    p3 = bitxor(bitxor(bitxor(bitxor(bitxor(bitxor(d(1), d(2)), d(3)), d(5)), d(7)), d(8)), d(11));
    p2 = bitxor(bitxor(bitxor(bitxor(bitxor(bitxor(d(3), d(4)), d(5)), d(6)), d(8)), d(10)), d(11));
    p1 = bitxor(bitxor(bitxor(bitxor(bitxor(bitxor(d(2), d(3)), d(4)), d(5)), d(7)), d(9)), d(10));
    p0 = bitxor(bitxor(bitxor(bitxor(bitxor(bitxor(d(1), d(2)), d(3)), d(4)), d(6)), d(8)), d(9));

    parity4 = bitor(bitshift(uint8(p3), 3), ...
              bitor(bitshift(uint8(p2), 2), ...
              bitor(bitshift(uint8(p1), 1), uint8(p0))));

    cw_rtl = bitor(bitshift(val, 4), uint16(parity4));
end
