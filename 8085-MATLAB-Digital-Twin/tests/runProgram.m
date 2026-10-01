function cpu = runProgram(bytes)
%RUNPROGRAM Load bytes at 0000H into a fresh CPU and run to HLT.
    cpu = CPU8085();
    cpu.loadProgram(bytes, 0);
    cpu.run(10000);
end
