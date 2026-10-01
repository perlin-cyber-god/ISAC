classdef InstructionDecoder
%INSTRUCTIONDECODER Decode 8085 opcodes (Phase 1 subset).
%   info = InstructionDecoder.decode(opcode) returns a struct:
%     opcode, valid, mnemonic, length (bytes), category,
%     dst, src (register codes, -1 if unused), rp (register pair or '').
%   Opcodes outside the Phase 1 subset return valid=false.
    methods (Static)
        function info = decode(op)
            op = assertByte(op, 'opcode');
            info = struct('opcode', op, 'valid', true, 'mnemonic', '', ...
                'length', 1, 'category', '', 'dst', -1, 'src', -1, 'rp', '');
            hi  = floor(op / 64);
            dst = mod(floor(op / 8), 8);
            src = mod(op, 8);
            if op == hex2dec('76')
                info = InstructionDecoder.fill(info, 'HLT', 1, 'control');
            elseif op == 0
                info = InstructionDecoder.fill(info, 'NOP', 1, 'control');
            elseif hi == 1
                info = InstructionDecoder.fill(info, 'MOV', 1, 'transfer');
                info.dst = dst; info.src = src;
            elseif hi == 2
                % 80-BF: ADD ADC SUB SBB ANA XRA ORA CMP  (ADC/SBB are Phase 2)
                names = {'ADD', 'ADC', 'SUB', 'SBB', 'ANA', 'XRA', 'ORA', 'CMP'};
                cats  = {'arith', '', 'arith', '', 'logic', 'logic', 'logic', 'logic'};
                if any(dst == [1 3])
                    info.valid = false;
                else
                    info = InstructionDecoder.fill(info, names{dst + 1}, 1, cats{dst + 1});
                    info.src = src;
                end
            elseif hi == 0 && src == 6
                info = InstructionDecoder.fill(info, 'MVI', 2, 'transfer');
                info.dst = dst;
            elseif hi == 0 && src == 4
                info = InstructionDecoder.fill(info, 'INR', 1, 'arith');
                info.dst = dst;
            elseif hi == 0 && src == 5
                info = InstructionDecoder.fill(info, 'DCR', 1, 'arith');
                info.dst = dst;
            elseif hi == 0 && src == 1 && mod(dst, 2) == 0
                rps = {'BC', 'DE', 'HL', 'SP'};
                info = InstructionDecoder.fill(info, 'LXI', 3, 'transfer');
                info.rp = rps{dst / 2 + 1};
            else
                switch op
                    case hex2dec('C6'), info = InstructionDecoder.fill(info, 'ADI', 2, 'arith');
                    case hex2dec('D6'), info = InstructionDecoder.fill(info, 'SUI', 2, 'arith');
                    case hex2dec('3A'), info = InstructionDecoder.fill(info, 'LDA', 3, 'transfer');
                    case hex2dec('32'), info = InstructionDecoder.fill(info, 'STA', 3, 'transfer');
                    case hex2dec('C3'), info = InstructionDecoder.fill(info, 'JMP', 3, 'branch');
                    case hex2dec('CA'), info = InstructionDecoder.fill(info, 'JZ', 3, 'branch');
                    case hex2dec('C2'), info = InstructionDecoder.fill(info, 'JNZ', 3, 'branch');
                    otherwise, info.valid = false;
                end
            end
        end
        function s = format(info, b1, b2)
            %FORMAT Human-readable text, e.g. 'MVI A,32H'. b1/b2 are operand bytes.
            if ~info.valid, s = 'DB ??'; return; end
            r = Registers.NAMES;
            switch info.mnemonic
                case 'MOV', s = sprintf('MOV %s,%s', r(info.dst + 1), r(info.src + 1));
                case 'MVI', s = sprintf('MVI %s,%02XH', r(info.dst + 1), b1);
                case {'INR', 'DCR'}, s = sprintf('%s %s', info.mnemonic, r(info.dst + 1));
                case {'ADD', 'SUB', 'ANA', 'ORA', 'XRA', 'CMP'}
                    s = sprintf('%s %s', info.mnemonic, r(info.src + 1));
                case {'ADI', 'SUI'}, s = sprintf('%s %02XH', info.mnemonic, b1);
                case 'LXI', s = sprintf('LXI %s,%04XH', info.rp, b2 * 256 + b1);
                case {'LDA', 'STA', 'JMP', 'JZ', 'JNZ'}
                    s = sprintf('%s %04XH', info.mnemonic, b2 * 256 + b1);
                otherwise, s = info.mnemonic;
            end
        end
    end
    methods (Static, Access = private)
        function info = fill(info, mnemonic, len, category)
            info.mnemonic = mnemonic; info.length = len; info.category = category;
        end
    end
end
