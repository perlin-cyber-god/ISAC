classdef Registers < handle
%REGISTERS 8085 programmer-visible registers.
%   8-bit: A B C D E H L.  16-bit: PC SP.
%   Register codes used in opcodes: B=0 C=1 D=2 E=3 H=4 L=5 M=6 A=7.
    properties
        A = 0
        B = 0
        C = 0
        D = 0
        E = 0
        H = 0
        L = 0
        PC = 0
        SP = 0
    end
    properties (Constant)
        NAMES = 'BCDEHLMA'
    end
    methods
        function set.A(obj, v),  obj.A  = assertByte(v, 'A');  end
        function set.B(obj, v),  obj.B  = assertByte(v, 'B');  end
        function set.C(obj, v),  obj.C  = assertByte(v, 'C');  end
        function set.D(obj, v),  obj.D  = assertByte(v, 'D');  end
        function set.E(obj, v),  obj.E  = assertByte(v, 'E');  end
        function set.H(obj, v),  obj.H  = assertByte(v, 'H');  end
        function set.L(obj, v),  obj.L  = assertByte(v, 'L');  end
        function set.PC(obj, v), obj.PC = assertWord(v, 'PC'); end
        function set.SP(obj, v), obj.SP = assertWord(v, 'SP'); end
        function reset(obj)
            obj.A = 0; obj.B = 0; obj.C = 0; obj.D = 0;
            obj.E = 0; obj.H = 0; obj.L = 0; obj.PC = 0; obj.SP = 0;
        end
        function v = getByCode(obj, code)
            if code == 6
                error('CPU8085:memoryOperand', 'Code 6 is M (memory); resolve via CPU.');
            end
            v = obj.(Registers.NAMES(code + 1));
        end
        function setByCode(obj, code, v)
            if code == 6
                error('CPU8085:memoryOperand', 'Code 6 is M (memory); resolve via CPU.');
            end
            obj.(Registers.NAMES(code + 1)) = v;
        end
        function v = getPair(obj, rp)
            switch rp
                case 'BC', v = obj.B * 256 + obj.C;
                case 'DE', v = obj.D * 256 + obj.E;
                case 'HL', v = obj.H * 256 + obj.L;
                case 'SP', v = obj.SP;
                otherwise, error('CPU8085:pair', 'Unknown register pair %s.', rp);
            end
        end
        function setPair(obj, rp, v)
            v = assertWord(v, rp);
            hi = floor(v / 256); lo = mod(v, 256);
            switch rp
                case 'BC', obj.B = hi; obj.C = lo;
                case 'DE', obj.D = hi; obj.E = lo;
                case 'HL', obj.H = hi; obj.L = lo;
                case 'SP', obj.SP = v;
                otherwise, error('CPU8085:pair', 'Unknown register pair %s.', rp);
            end
        end
    end
end
