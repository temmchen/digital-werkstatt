function c = asCells(value)
%ASCELLS Turn a jsondecode result (struct array, cell array or []) into a row cell array of structs.
if isempty(value)
    c = {};
elseif iscell(value)
    c = reshape(value, 1, []);
elseif isstruct(value)
    c = arrayfun(@(s) s, reshape(value, 1, []), 'UniformOutput', false);
else
    error('dw:io:badList', 'Expected a list of objects.');
end
end
