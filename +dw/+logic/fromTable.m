function r = fromTable(inputs, outputs, columns, kind)
%FROMTABLE Truth table -> equations ('min' simplified or 'dnf' normal form) and circuit.
%   r = dw.logic.fromTable({'A','B'}, {'Q'}, {'0110'})
%   columns  one char array per output, one character per row: '0', '1' or 'x'
if nargin < 4, kind = 'min'; end
inputs = cellstr(inputs);
outputs = cellstr(outputs);
columns = cellstr(columns);
if numel(inputs) < 1 || numel(inputs) > dw.logic.MAX_INPUTS
    dw.logic.fail('logic.errInputs', {dw.logic.MAX_INPUTS, numel(inputs)}, -1);
end
all = [inputs, outputs];
reserved = {'AND', 'UND', 'ET', 'OR', 'ODER', 'OU', 'NOT', 'NICHT', 'NON', 'XOR'};
for i = 1:numel(all)
    if isempty(regexp(all{i}, '^[A-Za-zÄÖÜäöüß_][A-Za-z0-9ÄÖÜäöüß_]*$', 'once')) || any(strcmp(reserved, upper(all{i})))
        dw.logic.fail('logic.errBadName', all(i), -1);
    end
end
for i = 1:numel(all)
    if sum(strcmp(all, all{i})) > 1
        dw.logic.fail('logic.errName', all(i), -1);
    end
end
n = numel(inputs);
equations = struct('name', {}, 'ast', {});
for j = 1:numel(outputs)
    if strcmp(kind, 'dnf')
        imps = dw.logic.canonical(columns{j}, n);
    else
        imps = dw.logic.minimize(columns{j}, n);
    end
    equations(j) = struct('name', outputs{j}, 'ast', dw.logic.sumOfProducts(imps, inputs));
end
r.inputs = inputs;
r.equations = equations;
r.table = dw.logic.tableOf(inputs, equations);
parts = arrayfun(@(e) [e.name ' = ' dw.logic.format(e.ast)], equations, 'UniformOutput', false);
r.circuit = dw.logic.buildCircuit(inputs, equations, strjoin(parts, '; '));
end
