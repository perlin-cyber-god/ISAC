classdef ALU
%ALU Pure 8-bit arithmetic/logic. Each method returns [result, flags].
%   flags is a struct; only flags the operation affects are present
%   (INR/DCR omit CY), so Flags.apply() leaves the others untouched.
%
%   IMPLEMENTATION ASSUMPTIONS (see PROJECT_README.md):
%   - Subtraction is modelled as A + ~B + 1 (two's complement). CY = borrow
%     (inverse of the adder carry-out). AC = carry out of bit 3 of that
%     complement addition (AC=1 means no nibble borrow).
%   - ANA sets AC=1 (documented 8085 behaviour). ORA/XRA clear AC and CY.
%   - DCR AC = carry out of bit 3 of A + FFH.
    methods (Static)
        function p = parity(v)
            %PARITY 1 if the byte has an even number of 1 bits.
            p = double(mod(sum(dec2bin(v) == '1'), 2) == 0);
        end
        function f = szp(r)
            f.S = double(r >= 128);
            f.Z = double(r == 0);
            f.P = ALU.parity(r);
        end
        function [r, f] = add(a, b, cin)
            if nargin < 3, cin = 0; end
            t = a + b + cin;
            r = mod(t, 256);
            f = ALU.szp(r);
            f.AC = double(bitand(a, 15) + bitand(b, 15) + cin > 15);
            f.CY = double(t > 255);
        end
        function [r, f] = sub(a, b, bin)
            if nargin < 3, bin = 0; end
            t = a - b - bin;
            r = mod(t, 256);
            f = ALU.szp(r);
            f.AC = double(bitand(a, 15) + bitand(255 - b, 15) + (1 - bin) > 15);
            f.CY = double(t < 0);
        end
        function [r, f] = inr(a)
            r = mod(a + 1, 256);
            f = ALU.szp(r);
            f.AC = double(bitand(a, 15) == 15);
        end
        function [r, f] = dcr(a)
            r = mod(a - 1, 256);
            f = ALU.szp(r);
            f.AC = double(bitand(a, 15) ~= 0);
        end
        function [r, f] = ana(a, b)
            r = bitand(a, b);
            f = ALU.szp(r); f.AC = 1; f.CY = 0;
        end
        function [r, f] = ora(a, b)
            r = bitor(a, b);
            f = ALU.szp(r); f.AC = 0; f.CY = 0;
        end
        function [r, f] = xra(a, b)
            r = bitxor(a, b);
            f = ALU.szp(r); f.AC = 0; f.CY = 0;
        end
        function [r, f] = cmp(a, b)
            %CMP Same flags as SUB; r is the (discarded) difference.
            [r, f] = ALU.sub(a, b, 0);
        end
    end
end
