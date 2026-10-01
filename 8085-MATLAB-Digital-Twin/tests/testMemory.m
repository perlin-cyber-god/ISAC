function tests = testMemory()
    tests = {@t_size_and_reset, @t_read_write, @t_bulk_load, @t_range_errors, @t_dump};
end
function t_size_and_reset()
    m = Memory();
    assertEq(numel(m.data), 65536, 'size');
    m.write(0, 1); m.write(hex2dec('FFFF'), 2);
    assertEq(m.read(hex2dec('FFFF')), 2, 'last address');
    m.reset();
    assertEq(m.read(0), 0, 'reset 0000H'); assertEq(m.read(hex2dec('FFFF')), 0, 'reset FFFFH');
end
function t_read_write()
    m = Memory();
    m.write(hex2dec('2050'), hex2dec('A5'));
    assertEq(m.read(hex2dec('2050')), hex2dec('A5'), 'readback');
    assertEq(m.read(hex2dec('2051')), 0, 'neighbour untouched');
end
function t_bulk_load()
    m = Memory();
    m.load(hex2dec('1000'), [1 2 3 4]);
    assertEq(m.dump(hex2dec('1000'), 4)', [1 2 3 4], 'bulk');
    assertError(@() m.load(hex2dec('FFFE'), [1 2 3]), 'CPU8085:range');
end
function t_range_errors()
    m = Memory();
    assertError(@() m.read(65536), 'CPU8085:range');
    assertError(@() m.read(-1), 'CPU8085:range');
    assertError(@() m.write(0, 256), 'CPU8085:range');
    assertError(@() m.write(0, -1), 'CPU8085:range');
    assertError(@() m.write(0.5, 1), 'CPU8085:range');
end
function t_dump()
    m = Memory(); m.write(5, 9);
    assertEq(m.dump(4, 3)', [0 9 0], 'dump');
end
