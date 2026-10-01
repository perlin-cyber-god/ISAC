function tests = testRegisters()
    tests = {@t_defaults, @t_8bit_range, @t_16bit_range, @t_pairs, @t_codes};
end
function t_defaults()
    r = Registers();
    assertEq(r.A + r.B + r.C + r.D + r.E + r.H + r.L + r.PC + r.SP, 0, 'zero');
end
function t_8bit_range()
    r = Registers(); r.A = 255; assertEq(r.A, 255, 'A=FFH');
    assertError(@() setA(r, 256), 'CPU8085:range');
    assertError(@() setA(r, -1), 'CPU8085:range');
end
function setA(r, v), r.A = v; end
function t_16bit_range()
    r = Registers(); r.PC = 65535; r.SP = hex2dec('FFFF');
    assertEq(r.PC, 65535, 'PC');
    assertError(@() setPC(r, 65536), 'CPU8085:range');
end
function setPC(r, v), r.PC = v; end
function t_pairs()
    r = Registers(); r.setPair('HL', hex2dec('2050'));
    assertEq(r.H, hex2dec('20'), 'H'); assertEq(r.L, hex2dec('50'), 'L');
    assertEq(r.getPair('HL'), hex2dec('2050'), 'HL');
    r.setPair('BC', hex2dec('1234')); assertEq(r.B, hex2dec('12'), 'B'); assertEq(r.C, hex2dec('34'), 'C');
    r.setPair('SP', hex2dec('FF00')); assertEq(r.SP, hex2dec('FF00'), 'SP');
end
function t_codes()
    r = Registers(); r.setByCode(0, 1); r.setByCode(7, 2); r.setByCode(5, 3);
    assertEq(r.B, 1, 'code0=B'); assertEq(r.A, 2, 'code7=A'); assertEq(r.L, 3, 'code5=L');
    assertError(@() r.getByCode(6), 'CPU8085:memoryOperand');
end
