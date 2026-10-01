function tests = testALU()
    tests = {@t_add, @t_add_carry_zero, @t_add_aux, @t_add_sign_parity, @t_sub, ...
             @t_sub_borrow_zero, @t_sub_aux, @t_inr_dcr, @t_logic, @t_cmp};
end
function t_add()
    [r, f] = ALU.add(hex2dec('32'), hex2dec('14'));
    assertEq(r, hex2dec('46'), 'result'); assertEq(f.CY, 0, 'CY'); assertEq(f.Z, 0, 'Z');
end
function t_add_carry_zero()
    [r, f] = ALU.add(255, 1);
    assertEq(r, 0, 'wrap'); assertEq(f.CY, 1, 'CY'); assertEq(f.Z, 1, 'Z');
    assertEq(f.S, 0, 'S'); assertEq(f.P, 1, 'P (00H even)'); assertEq(f.AC, 1, 'AC (F+1)');
end
function t_add_aux()
    [~, f] = ALU.add(hex2dec('0F'), hex2dec('01')); assertEq(f.AC, 1, 'AC set');
    [~, f] = ALU.add(hex2dec('0E'), hex2dec('01')); assertEq(f.AC, 0, 'AC clear');
    [r, f] = ALU.add(hex2dec('0F'), hex2dec('00'), 1); assertEq(r, 16, 'adc'); assertEq(f.AC, 1, 'AC via cin');
end
function t_add_sign_parity()
    [r, f] = ALU.add(hex2dec('7F'), 1);
    assertEq(r, hex2dec('80'), 'result'); assertEq(f.S, 1, 'S'); assertEq(f.P, 0, 'P (80H odd)'); assertEq(f.CY, 0, 'CY');
end
function t_sub()
    [r, f] = ALU.sub(hex2dec('50'), hex2dec('20'));
    assertEq(r, hex2dec('30'), 'result'); assertEq(f.CY, 0, 'CY'); assertEq(f.Z, 0, 'Z');
end
function t_sub_borrow_zero()
    [r, f] = ALU.sub(hex2dec('10'), hex2dec('20'));
    assertEq(r, hex2dec('F0'), 'wrap'); assertEq(f.CY, 1, 'borrow'); assertEq(f.S, 1, 'S');
    [r, f] = ALU.sub(5, 5); assertEq(r, 0, 'zero'); assertEq(f.Z, 1, 'Z'); assertEq(f.CY, 0, 'no borrow');
end
function t_sub_aux()
    % Assumption: AC = carry out of bit 3 of A + ~B + 1
    [~, f] = ALU.sub(hex2dec('11'), hex2dec('01')); assertEq(f.AC, 1, 'no nibble borrow -> AC=1');
    [~, f] = ALU.sub(hex2dec('10'), hex2dec('01')); assertEq(f.AC, 0, 'nibble borrow -> AC=0');
end
function t_inr_dcr()
    [r, f] = ALU.inr(hex2dec('FF')); assertEq(r, 0, 'inr wrap'); assertEq(f.Z, 1, 'Z');
    assertEq(isfield(f, 'CY'), 0, 'INR leaves CY alone'); assertEq(f.AC, 1, 'AC');
    [r, f] = ALU.dcr(0); assertEq(r, 255, 'dcr wrap'); assertEq(f.S, 1, 'S');
    assertEq(isfield(f, 'CY'), 0, 'DCR leaves CY alone'); assertEq(f.AC, 0, 'AC (low nibble 0)');
    [~, f] = ALU.dcr(hex2dec('11')); assertEq(f.AC, 1, 'AC (low nibble nonzero)');
end
function t_logic()
    [r, f] = ALU.ana(hex2dec('F0'), hex2dec('3C'));
    assertEq(r, hex2dec('30'), 'ANA'); assertEq(f.AC, 1, 'ANA AC=1'); assertEq(f.CY, 0, 'ANA CY=0');
    [r, f] = ALU.ora(hex2dec('F0'), hex2dec('0F'));
    assertEq(r, 255, 'ORA'); assertEq(f.AC, 0, 'ORA AC'); assertEq(f.CY, 0, 'ORA CY'); assertEq(f.S, 1, 'S');
    [r, f] = ALU.xra(hex2dec('AA'), hex2dec('AA'));
    assertEq(r, 0, 'XRA'); assertEq(f.Z, 1, 'Z'); assertEq(f.P, 1, 'P');
end
function t_cmp()
    [~, f] = ALU.cmp(5, 5); assertEq(f.Z, 1, 'equal Z'); assertEq(f.CY, 0, 'equal CY');
    [~, f] = ALU.cmp(5, 6); assertEq(f.CY, 1, 'A<B CY'); assertEq(f.Z, 0, 'A<B Z');
    [~, f] = ALU.cmp(6, 5); assertEq(f.CY, 0, 'A>B CY');
end
