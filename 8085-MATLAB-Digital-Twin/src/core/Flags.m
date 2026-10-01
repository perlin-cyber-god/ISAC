classdef Flags < handle
%FLAGS 8085 flags S, Z, AC, P, CY. Always 0 or 1.
    properties
        S = 0
        Z = 0
        AC = 0
        P = 0
        CY = 0
    end
    methods
        function set.S(obj, v),  obj.S  = Flags.bit(v, 'S');  end
        function set.Z(obj, v),  obj.Z  = Flags.bit(v, 'Z');  end
        function set.AC(obj, v), obj.AC = Flags.bit(v, 'AC'); end
        function set.P(obj, v),  obj.P  = Flags.bit(v, 'P');  end
        function set.CY(obj, v), obj.CY = Flags.bit(v, 'CY'); end
        function reset(obj)
            obj.S = 0; obj.Z = 0; obj.AC = 0; obj.P = 0; obj.CY = 0;
        end
        function apply(obj, f)
            %APPLY Update only the flags present as fields of struct f.
            names = fieldnames(f);
            for k = 1:numel(names)
                obj.(names{k}) = f.(names{k});
            end
        end
        function s = toStruct(obj)
            s = struct('S', obj.S, 'Z', obj.Z, 'AC', obj.AC, 'P', obj.P, 'CY', obj.CY);
        end
    end
    methods (Static, Access = private)
        function v = bit(v, name)
            if ~(isnumeric(v) || islogical(v)) || ~isscalar(v) || ~(v == 0 || v == 1)
                error('CPU8085:flag', 'Flag %s must be 0 or 1.', name);
            end
            v = double(v);
        end
    end
end
