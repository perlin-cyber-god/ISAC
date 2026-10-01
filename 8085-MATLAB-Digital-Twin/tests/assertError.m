function assertError(fn, id)
%ASSERTERROR Fail unless fn() throws an error with identifier id.
    try
        fn();
    catch e
        if ~strcmp(e.identifier, id)
            error('test:fail', 'Expected error %s but got %s', id, e.identifier);
        end
        return;
    end
    error('test:fail', 'Expected error %s but none was thrown', id);
end
