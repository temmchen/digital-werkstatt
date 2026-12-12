function table = findTable(ex, result)
%FINDTABLE Values seen in the diagram for every output of ex.task.find.
%   table.<id>: one character per truth-table row, '0'/'1' where the combination
%   occurs in the diagram, 'x' where it never occurs (free). Same as findTable in exercise.js.
if nargin < 2, result = dw.sim.simulate(ex.circuit, ex.stimulus); end
n = numel(ex.circuit.inputs);
cols = cellfun(@(s) dw.sim.signalString(result, s.id), ex.circuit.inputs, 'UniformOutput', false);
table = struct();
for j = 1:numel(ex.task.find)
    id = ex.task.find{j};
    out = dw.sim.signalString(result, id);
    v = repmat('x', 1, 2 ^ n);
    for k = 1:result.steps
        if isfield(result, 'unstable') && numel(result.unstable) >= k && result.unstable(k), continue, end
        row = 0;
        for i = 1:n
            row = row * 2 + (cols{i}(k) == '1');
        end
        v(row + 1) = out(k);
    end
    table.(id) = v;
end
end
