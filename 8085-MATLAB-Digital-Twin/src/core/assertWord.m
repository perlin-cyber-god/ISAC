function v = assertWord(v, name)
%ASSERTWORD Validate a 16-bit value (0000H-FFFFH) and return it as double.
    if nargin < 2, name = 'value'; end
    if ~(isnumeric(v) && isscalar(v) && v == fix(v) && v >= 0 && v <= 65535)
        error('CPU8085:range', '%s must be an integer 0000H-FFFFH.', name);
    end
    v = double(v);
end
