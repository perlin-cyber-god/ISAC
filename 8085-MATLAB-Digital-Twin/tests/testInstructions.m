function tests = testInstructions()
    tests = {@t_spec_example, @t_adi_carry_zero, @t_pc_movement, @t_hlt, @t_mov_mvi, ...
             @t_lxi_mov_m, @t_lda_sta, @t_sub_sui, @t_logic_ops, @t_cmp_no_change, ...
             @t_inr_dcr, @t_jmp, @t_jz_jnz, @t_countdown_loop, @t_unsupported, @t_reset, @t_step_noop_after_hlt};
end
function t_spec_example()
    % MVI A,32H ; MVI B,14H ; ADD B ; HLT
    cpu = runProgram([hex2dec('3E') hex2dec('32') hex2dec('06') hex2dec('14') hex2dec('80') hex2dec('76')]);
    assertEq(cpu.regs.A, hex2dec('46'), 'A'); assertEq(cpu.halted, 1, 'halted');
    assertEq(cpu.instructionCount, 4, 'count');
end
function t_adi_carry_zero()
    % MVI A,0FFH ; ADI 01H ; HLT
    cpu = runProgram([hex2dec('3E') 255 hex2dec('C6') 1 hex2dec('76')]);
    assertEq(cpu.regs.A, 0, 'A'); assertEq(cpu.flags.CY, 1, 'CY'); assertEq(cpu.flags.Z, 1, 'Z');
    assertEq(cpu.flags.S, 0, 'S'); assertEq(cpu.flags.P, 1, 'P'); assertEq(cpu.flags.AC, 1, 'AC');
end
function t_pc_movement()
    cpu = CPU8085();
    cpu.loadProgram([hex2dec('00') hex2dec('3E') 5 hex2dec('01') 1 2 hex2dec('76')], hex2dec('0100'));
    assertEq(cpu.regs.PC, hex2dec('0100'), 'start');
    cpu.step(); assertEq(cpu.regs.PC, hex2dec('0101'), 'NOP +1');
    cpu.step(); assertEq(cpu.regs.PC, hex2dec('0103'), 'MVI +2');
    cpu.step(); assertEq(cpu.regs.PC, hex2dec('0106'), 'LXI +3');
end
function t_hlt()
    cpu = CPU8085(); cpu.loadProgram([hex2dec('76') hex2dec('3E') 9], 0);
    cpu.step();
    assertEq(cpu.halted, 1, 'halted'); assertEq(cpu.regs.PC, 1, 'PC after HLT');
    assertEq(cpu.run(), 0, 'run does nothing when halted'); assertEq(cpu.regs.A, 0, 'A untouched');
end
function t_mov_mvi()
    % MVI B,55H ; MOV A,B ; MOV C,A ; HLT
    cpu = runProgram([hex2dec('06') hex2dec('55') hex2dec('78') hex2dec('4F') hex2dec('76')]);
    assertEq(cpu.regs.A, hex2dec('55'), 'A'); assertEq(cpu.regs.C, hex2dec('55'), 'C');
end
function t_lxi_mov_m()
    % LXI H,2050H ; MVI M,7AH ; MOV A,M ; HLT
    cpu = runProgram([hex2dec('21') hex2dec('50') hex2dec('20') hex2dec('36') hex2dec('7A') hex2dec('7E') hex2dec('76')]);
    assertEq(cpu.regs.H, hex2dec('20'), 'H'); assertEq(cpu.regs.L, hex2dec('50'), 'L');
    assertEq(cpu.mem.read(hex2dec('2050')), hex2dec('7A'), 'mem'); assertEq(cpu.regs.A, hex2dec('7A'), 'A');
    cpu = runProgram([hex2dec('31') hex2dec('00') hex2dec('FF') hex2dec('76')]);   % LXI SP,FF00H
    assertEq(cpu.regs.SP, hex2dec('FF00'), 'SP');
end
function t_lda_sta()
    % MVI A,99H ; STA 3000H ; MVI A,0 ; LDA 3000H ; HLT
    cpu = runProgram([hex2dec('3E') hex2dec('99') hex2dec('32') 0 hex2dec('30') hex2dec('3E') 0 hex2dec('3A') 0 hex2dec('30') hex2dec('76')]);
    assertEq(cpu.mem.read(hex2dec('3000')), hex2dec('99'), 'stored'); assertEq(cpu.regs.A, hex2dec('99'), 'loaded');
end
function t_sub_sui()
    % MVI A,50H ; MVI B,20H ; SUB B ; SUI 30H ; HLT
    cpu = runProgram([hex2dec('3E') hex2dec('50') hex2dec('06') hex2dec('20') hex2dec('90') hex2dec('D6') hex2dec('30') hex2dec('76')]);
    assertEq(cpu.regs.A, 0, 'A'); assertEq(cpu.flags.Z, 1, 'Z'); assertEq(cpu.flags.CY, 0, 'CY');
    % MVI A,10H ; SUI 20H ; HLT -> borrow
    cpu = runProgram([hex2dec('3E') hex2dec('10') hex2dec('D6') hex2dec('20') hex2dec('76')]);
    assertEq(cpu.regs.A, hex2dec('F0'), 'A'); assertEq(cpu.flags.CY, 1, 'CY'); assertEq(cpu.flags.S, 1, 'S');
end
function t_logic_ops()
    % MVI A,0F0H ; MVI B,3CH ; ANA B ; HLT
    cpu = runProgram([hex2dec('3E') hex2dec('F0') hex2dec('06') hex2dec('3C') hex2dec('A0') hex2dec('76')]);
    assertEq(cpu.regs.A, hex2dec('30'), 'ANA'); assertEq(cpu.flags.AC, 1, 'AC'); assertEq(cpu.flags.CY, 0, 'CY');
    % ORA B
    cpu = runProgram([hex2dec('3E') hex2dec('F0') hex2dec('06') hex2dec('0F') hex2dec('B0') hex2dec('76')]);
    assertEq(cpu.regs.A, 255, 'ORA');
    % XRA A clears A, sets Z
    cpu = runProgram([hex2dec('3E') hex2dec('77') hex2dec('AF') hex2dec('76')]);
    assertEq(cpu.regs.A, 0, 'XRA A'); assertEq(cpu.flags.Z, 1, 'Z');
end
function t_cmp_no_change()
    % MVI A,05H ; MVI B,06H ; CMP B ; HLT
    cpu = runProgram([hex2dec('3E') 5 hex2dec('06') 6 hex2dec('B8') hex2dec('76')]);
    assertEq(cpu.regs.A, 5, 'A unchanged'); assertEq(cpu.flags.CY, 1, 'CY'); assertEq(cpu.flags.Z, 0, 'Z');
end
function t_inr_dcr()
    % MVI B,0FFH ; INR B ; HLT  -> B=0, Z=1, CY untouched
    cpu = CPU8085(); cpu.flags.CY = 1;
    cpu.loadProgram([hex2dec('06') 255 hex2dec('04') hex2dec('76')], 0); cpu.run();
    assertEq(cpu.regs.B, 0, 'B'); assertEq(cpu.flags.Z, 1, 'Z'); assertEq(cpu.flags.CY, 1, 'CY preserved');
    % LXI H,2000H ; MVI M,01H ; DCR M ; HLT
    cpu = runProgram([hex2dec('21') 0 hex2dec('20') hex2dec('36') 1 hex2dec('35') hex2dec('76')]);
    assertEq(cpu.mem.read(hex2dec('2000')), 0, 'DCR M'); assertEq(cpu.flags.Z, 1, 'Z');
end
function t_jmp()
    % JMP 0005H ; MVI A,11H (skipped) ; NOP? -> at 0005: HLT
    cpu = runProgram([hex2dec('C3') 5 0 hex2dec('3E') hex2dec('11') hex2dec('76')]);
    assertEq(cpu.regs.A, 0, 'skipped MVI'); assertEq(cpu.regs.PC, 6, 'PC after HLT at 0005H');
end
function t_jz_jnz()
    % XRA A ; JZ 0006H ; MVI A,11H ; HLT(0005) ... target 0006 is NOP? layout below
    % 0000 AF | 0001 CA 07 00 | 0004 3E 11 | 0006 76 | 0007 3E 22 | 0009 76
    cpu = runProgram([hex2dec('AF') hex2dec('CA') 7 0 hex2dec('3E') hex2dec('11') hex2dec('76') hex2dec('3E') hex2dec('22') hex2dec('76')]);
    assertEq(cpu.regs.A, hex2dec('22'), 'JZ taken');
    % MVI A,1 ; ORA A (Z=0) ; JZ 0009H (not taken) ; MVI B,33H ; HLT
    cpu = runProgram([hex2dec('3E') 1 hex2dec('B7') hex2dec('CA') 9 0 hex2dec('06') hex2dec('33') hex2dec('76')]);
    assertEq(cpu.regs.B, hex2dec('33'), 'JZ not taken');
    % JNZ taken: MVI A,1 ; ORA A ; JNZ 0008H ; MVI B,44H ; HLT(0007) ; 0008: MVI C,55H ; HLT
    cpu = runProgram([hex2dec('3E') 1 hex2dec('B7') hex2dec('C2') 8 0 hex2dec('06') hex2dec('44') hex2dec('0E') hex2dec('55') hex2dec('76')]);
    assertEq(cpu.regs.C, hex2dec('55'), 'JNZ taken'); assertEq(cpu.regs.B, 0, 'B skipped');
end
function t_countdown_loop()
    % MVI B,05H ; MVI A,00H ; loop(0004): ADD B? -> use INR A ; DCR B ; JNZ 0004H ; HLT
    % 0000 06 05 | 0002 3E 00 | 0004 3C? INR A is 3C | 0005 05 | 0006 C2 04 00 | 0009 76
    cpu = runProgram([hex2dec('06') 5 hex2dec('3E') 0 hex2dec('3C') hex2dec('05') hex2dec('C2') 4 0 hex2dec('76')]);
    assertEq(cpu.regs.A, 5, 'A counted to 5'); assertEq(cpu.regs.B, 0, 'B'); assertEq(cpu.flags.Z, 1, 'Z');
end
function t_unsupported()
    cpu = CPU8085(); cpu.loadProgram([hex2dec('CD') 0 0], 0);
    assertError(@() cpu.step(), 'CPU8085:unsupportedOpcode');
end
function t_reset()
    cpu = runProgram([hex2dec('3E') 9 hex2dec('76')]);
    cpu.reset();
    assertEq(cpu.regs.A, 0, 'A'); assertEq(cpu.regs.PC, 0, 'PC'); assertEq(cpu.halted, 0, 'halted');
    assertEq(cpu.mem.read(1), 9, 'memory preserved by reset');
end
function t_step_noop_after_hlt()
    cpu = runProgram(hex2dec('76'));
    pc = cpu.regs.PC; cpu.step(); assertEq(cpu.regs.PC, pc, 'PC frozen');
end
