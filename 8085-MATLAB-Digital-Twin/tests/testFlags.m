function tests = testFlags()
    tests = {@t_reset_and_valid, @t_rejects_invalid, @t_apply_partial, @t_parity};
end
function t_reset_and_valid()
    f = Flags(); f.S = 1; f.CY = 1; f.reset();
    assertEq(f.S + f.Z + f.AC + f.P + f.CY, 0, 'all clear');
end
function t_rejects_invalid()
    f = Flags();
    assertError(@() setFlag(f, 2), 'CPU8085:flag');
    assertError(@() setFlag(f, -1), 'CPU8085:flag');
end
function setFlag(f, v), f.Z = v; end
function t_apply_partial()
    f = Flags(); f.CY = 1;
    s.Z = 1; s.P = 1;          % no CY field: CY must be preserved
    f.apply(s);
    assertEq(f.CY, 1, 'CY preserved'); assertEq(f.Z, 1, 'Z set'); assertEq(f.P, 1, 'P set');
end
function t_parity()
    assertEq(ALU.parity(0), 1, '00H even');
    assertEq(ALU.parity(1), 0, '01H odd');
    assertEq(ALU.parity(3), 1, '03H even');
    assertEq(ALU.parity(255), 1, 'FFH even');
    assertEq(ALU.parity(hex2dec('7F')), 0, '7FH odd');
end
