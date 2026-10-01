classdef Memory < handle
%MEMORY 64 KB byte-addressable memory (0000H-FFFFH).
    properties (SetAccess = private)
        data   % uint8 column vector, 65536 x 1
    end
    methods
        function obj = Memory()
            obj.reset();
        end
        function reset(obj)
            obj.data = zeros(65536, 1, 'uint8');
        end
        function v = read(obj, addr)
            addr = assertWord(addr, 'address');
            v = double(obj.data(addr + 1));
        end
        function write(obj, addr, value)
            addr  = assertWord(addr, 'address');
            value = assertByte(value, 'data');
            obj.data(addr + 1) = uint8(value);
        end
        function load(obj, addr, bytes)
            %LOAD Bulk-load a vector of bytes starting at addr (no wrap-around).
            addr = assertWord(addr, 'address');
            bytes = bytes(:);
            if addr + numel(bytes) > 65536
                error('CPU8085:range', 'Bulk load exceeds FFFFH.');
            end
            for k = 1:numel(bytes)
                assertByte(bytes(k), 'byte');
            end
            obj.data(addr + 1 : addr + numel(bytes)) = uint8(bytes);
        end
        function b = dump(obj, addr, count)
            %DUMP Inspect count bytes from addr (returns double column).
            addr = assertWord(addr, 'address');
            if addr + count > 65536
                error('CPU8085:range', 'Dump exceeds FFFFH.');
            end
            b = double(obj.data(addr + 1 : addr + count));
        end
    end
end
