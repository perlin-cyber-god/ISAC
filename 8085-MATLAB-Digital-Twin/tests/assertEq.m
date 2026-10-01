function assertEq(actual, expected, msg)
%ASSERTEQ Fail with a hex-friendly message if actual ~= expected.
    if nargin < 3, msg = ''; end
    if ~isequal(double(actual), double(expected))
        error('test:fail', '%s expected %s (0x%X) but got %s (0x%X)', msg, ...
            num2str(expected), expected, num2str(actual), actual);
    end
end
