function tests = testDecoder()
    tests = {@t_lengths, @t_mnemonics, @t_operand_fields, @t_invalid, @t_format};
end
function i = d(op), i = InstructionDecoder.decode(hex2dec(op)); end
function t_lengths()
    assertEq(d('00').length, 1, 'NOP'); assertEq(d('76').length, 1, 'HLT');
    assertEq(d('3E').length, 2, 'MVI'); assertEq(d('C6').length, 2, 'ADI'); assertEq(d('D6').length, 2, 'SUI');
    assertEq(d('01').length, 3, 'LXI'); assertEq(d('3A').length, 3, 'LDA'); assertEq(d('32').length, 3, 'STA');
    assertEq(d('C3').length, 3, 'JMP'); assertEq(d('CA').length, 3, 'JZ'); assertEq(d('C2').length, 3, 'JNZ');
    assertEq(d('78').length, 1, 'MOV'); assertEq(d('80').length, 1, 'ADD');
end
function t_mnemonics()
    exp = {'3E','MVI'; '78','MOV'; '7E','MOV'; '76','HLT'; '80','ADD'; '90','SUB'; 'A0','ANA'; ...
           'B0','ORA'; 'A8','XRA'; 'B8','CMP'; '04','INR'; '3D','DCR'; '11','LXI'; '31','LXI'; '00','NOP'};
    for k = 1:size(exp, 1)
        assertEq(strcmp(d(exp{k,1}).mnemonic, exp{k,2}), 1, ['opcode ' exp{k,1}]);
    end
end
function t_operand_fields()
    i = d('47'); assertEq(i.dst, 0, 'MOV B,A dst=B'); assertEq(i.src, 7, 'src=A');
    i = d('3E'); assertEq(i.dst, 7, 'MVI A dst');
    i = d('36'); assertEq(i.dst, 6, 'MVI M dst');
    i = d('86'); assertEq(i.src, 6, 'ADD M src');
    assertEq(strcmp(d('01').rp, 'BC'), 1, 'LXI B'); assertEq(strcmp(d('31').rp, 'SP'), 1, 'LXI SP');
end
function t_invalid()
    assertEq(d('CD').valid, 0, 'CALL is Phase 2');
    assertEq(d('88').valid, 0, 'ADC is Phase 2');
    assertEq(d('20').valid, 0, 'RIM is Phase 2');
end
function t_format()
    assertEq(strcmp(InstructionDecoder.format(d('3E'), hex2dec('32'), 0), 'MVI A,32H'), 1, 'MVI');
    assertEq(strcmp(InstructionDecoder.format(d('80'), 0, 0), 'ADD B'), 1, 'ADD B');
    assertEq(strcmp(InstructionDecoder.format(d('C3'), hex2dec('00'), hex2dec('20')), 'JMP 2000H'), 1, 'JMP');
    assertEq(strcmp(InstructionDecoder.format(d('21'), hex2dec('50'), hex2dec('20')), 'LXI HL,2050H'), 1, 'LXI');
end
