function r = fromEquations(text)
%FROMEQUATIONS Equations -> inputs, equations, truth table and circuit.
%   r = dw.logic.fromEquations('S = A ⊕ B; C = A ∧ B')
[r.inputs, r.equations] = dw.logic.parse(text);
r.table = dw.logic.tableOf(r.inputs, r.equations);
r.circuit = dw.logic.buildCircuit(r.inputs, r.equations, titleOf(r.equations));
end

function t = titleOf(equations)
parts = arrayfun(@(e) [e.name ' = ' dw.logic.format(e.ast)], equations, 'UniformOutput', false);
t = strjoin(parts, '; ');
end
