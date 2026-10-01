function v = assertByte(v, name)
%ASSERTBYTE Validate an 8-bit value (00H-FFH) and return it as double.
    if nargin < 2, name = 'value'; end
    if ~(isnumeric(v) && isscalar(v) && v == fix(v) && v >= 0 && v <= 255)
        error('CPU8085:range', '%s must be an integer 00H-FFH.', name);
    end
    v = double(v);
end
