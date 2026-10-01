classdef CPU8085 < handle
%CPU8085 Functional (instruction-level) model of the programmer-visible 8085.
%   Phase 1: no timing, no T-states, no bus signals.
    properties
        regs
        flags
        mem
        halted = false
        IR = 0                 % last fetched opcode
        instructionCount = 0
    end
    methods
        function obj = CPU8085()
            obj.regs = Registers();
            obj.flags = Flags();
            obj.mem = Memory();
            obj.reset();
        end
        function reset(obj)
            %RESET Clear registers, flags, PC, SP. Memory is NOT cleared
            %   (as on hardware); use cpu.mem.reset() for that.
            obj.regs.reset();
            obj.flags.reset();
            obj.halted = false;
            obj.IR = 0;
            obj.instructionCount = 0;
        end
        function loadProgram(obj, bytes, startAddr)
            if nargin < 3, startAddr = 0; end
            obj.mem.load(startAddr, bytes);
            obj.regs.PC = startAddr;
            obj.halted = false;
        end
        function info = step(obj)
            %STEP Execute one instruction. No-op once halted.
            info = [];
            if obj.halted, return; end
            op = obj.mem.read(obj.regs.PC);
            info = InstructionDecoder.decode(op);
            if ~info.valid
                error('CPU8085:unsupportedOpcode', ...
                    'Opcode %02XH at %04XH is not implemented.', op, obj.regs.PC);
            end
            obj.IR = op;
            b1 = 0; b2 = 0;
            if info.length >= 2, b1 = obj.mem.read(mod(obj.regs.PC + 1, 65536)); end
            if info.length >= 3, b2 = obj.mem.read(mod(obj.regs.PC + 2, 65536)); end
            obj.regs.PC = mod(obj.regs.PC + info.length, 65536);   % PC now points to next instruction
            obj.execute(info, b1, b2);
            obj.instructionCount = obj.instructionCount + 1;
        end
        function n = run(obj, maxInstructions)
            %RUN Execute until HLT or maxInstructions (default 100000).
            if nargin < 2, maxInstructions = 100000; end
            n = 0;
            while ~obj.halted && n < maxInstructions
                obj.step();
                n = n + 1;
            end
        end
    end
    methods (Access = private)
        function v = readOperand(obj, code)
            if code == 6, v = obj.mem.read(obj.regs.getPair('HL'));
            else,         v = obj.regs.getByCode(code); end
        end
        function writeOperand(obj, code, v)
            if code == 6, obj.mem.write(obj.regs.getPair('HL'), v);
            else,         obj.regs.setByCode(code, v); end
        end
        function execute(obj, info, b1, b2)
            addr16 = b2 * 256 + b1;
            A = obj.regs.A;
            switch info.mnemonic
                case 'NOP'
                case 'HLT', obj.halted = true;
                case 'MOV', obj.writeOperand(info.dst, obj.readOperand(info.src));
                case 'MVI', obj.writeOperand(info.dst, b1);
                case 'LXI', obj.regs.setPair(info.rp, addr16);
                case 'LDA', obj.regs.A = obj.mem.read(addr16);
                case 'STA', obj.mem.write(addr16, A);
                case 'ADD', obj.accumulate('add', obj.readOperand(info.src));
                case 'ADI', obj.accumulate('add', b1);
                case 'SUB', obj.accumulate('sub', obj.readOperand(info.src));
                case 'SUI', obj.accumulate('sub', b1);
                case 'ANA', obj.accumulate('ana', obj.readOperand(info.src));
                case 'ORA', obj.accumulate('ora', obj.readOperand(info.src));
                case 'XRA', obj.accumulate('xra', obj.readOperand(info.src));
                case 'CMP'
                    [~, f] = ALU.cmp(A, obj.readOperand(info.src));
                    obj.flags.apply(f);
                case 'INR'
                    [r, f] = ALU.inr(obj.readOperand(info.dst));
                    obj.writeOperand(info.dst, r); obj.flags.apply(f);
                case 'DCR'
                    [r, f] = ALU.dcr(obj.readOperand(info.dst));
                    obj.writeOperand(info.dst, r); obj.flags.apply(f);
                case 'JMP', obj.regs.PC = addr16;
                case 'JZ',  if obj.flags.Z == 1, obj.regs.PC = addr16; end
                case 'JNZ', if obj.flags.Z == 0, obj.regs.PC = addr16; end
                otherwise
                    error('CPU8085:internal', 'Decoded but not executable: %s', info.mnemonic);
            end
        end
        function accumulate(obj, op, operand)
            switch op
                case 'add', [r, f] = ALU.add(obj.regs.A, operand, 0);
                case 'sub', [r, f] = ALU.sub(obj.regs.A, operand, 0);
                case 'ana', [r, f] = ALU.ana(obj.regs.A, operand);
                case 'ora', [r, f] = ALU.ora(obj.regs.A, operand);
                case 'xra', [r, f] = ALU.xra(obj.regs.A, operand);
            end
            obj.regs.A = r;
            obj.flags.apply(f);
        end
    end
end
