function tt = truthTable(circuit)
%TRUTHTABLE Truth table of a combinational circuit (up to 6 inputs).
%   tt.inputs / tt.outputs   ids,  tt.inputNames / tt.outputNames
%   tt.in    2^n-by-n (first input is the most significant column)
%   tt.out   2^n-by-m
%   tt.valid false if the circuit is not combinational or has more than 6 inputs
circuit = dw.io.normalizeCircuit(circuit);
n = numel(circuit.inputs);
tt = struct('valid', false, 'inputs', {{}}, 'outputs', {{}}, 'inputNames', {{}}, 'outputNames', {{}}, ...
    'in', [], 'out', []);
tt.inputs = cellfun(@(s) s.id, circuit.inputs, 'UniformOutput', false);
tt.outputs = cellfun(@(s) s.id, circuit.outputs, 'UniformOutput', false);
tt.inputNames = cellfun(@(s) s.name, circuit.inputs, 'UniformOutput', false);
tt.outputNames = cellfun(@(s) s.name, circuit.outputs, 'UniformOutput', false);
if n < 1 || n > 6 || ~dw.exercise.isCombinational(circuit)
    return
end
rows = 2 ^ n;
stim = struct();
tt.in = zeros(rows, n);
for i = 1:n
    tt.in(:, i) = bitget((0:rows - 1).', n - i + 1);
    stim.(tt.inputs{i}) = char('0' + tt.in(:, i).');
end
result = dw.sim.simulate(circuit, stim, rows);
tt.out = zeros(rows, numel(tt.outputs));
for j = 1:numel(tt.outputs)
    tt.out(:, j) = dw.sim.signalString(result, tt.outputs{j}).' == '1';
end
tt.valid = ~any(result.unstable);
end
