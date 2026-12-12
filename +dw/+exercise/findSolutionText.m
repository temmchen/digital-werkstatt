function [text, sol] = findSolutionText(ex, result)
%FINDSOLUTIONTEXT Shortest equations that fit the diagram, e.g. 'Q = A ∧ ¬B' (one line per output).
%   sol.<id> holds the right-hand side. Same as findSolution in exercise.js.
if nargin < 2, result = dw.sim.simulate(ex.circuit, ex.stimulus); end
names = cellfun(@(s) s.name, ex.circuit.inputs, 'UniformOutput', false);
table = dw.exercise.findTable(ex, result);
lines = cell(1, numel(ex.task.find));
sol = struct();
for j = 1:numel(ex.task.find)
    id = ex.task.find{j};
    sol.(id) = dw.logic.format(dw.logic.sumOfProducts(dw.logic.minimize(table.(id), numel(names)), names));
    lines{j} = [outputName(ex, id) ' = ' sol.(id)];
end
text = strjoin(lines, newline);
end

function name = outputName(ex, id)
name = id;
for i = 1:numel(ex.circuit.outputs)
    if strcmp(ex.circuit.outputs{i}.id, id), name = ex.circuit.outputs{i}.name; end
end
end
