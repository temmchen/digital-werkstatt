function ex = asExercise(circuit, title)
%ASEXERCISE Wrap any circuit as an exercise, so that worksheets can be made from it.
%   All outputs have to be drawn, counter states filled in; combinational
%   circuits also get an empty truth table.
circuit = dw.io.normalizeCircuit(circuit);
if nargin < 2 || isempty(title)
    title = circuit.title;
elseif ischar(title) || isstring(title)
    title = struct('de', char(title), 'fr', char(title));
end
empty = struct('de', '', 'fr', '');
ex = struct('format', 'digital-werkstatt-exercise/1', 'id', '', 'level', 0, 'type', 'Z', 'title', title, ...
    'text', empty, 'practice', empty, 'hints', struct('de', {{}}, 'fr', {{}}), 'file', '');
ex.circuit = circuit;
ex.stimulus = circuit.stimulus;
net = dw.sim.compile(circuit);
counters = {net.blocks(strcmp({net.blocks.category}, 'counter')).id};
ex.task = struct('draw', {cellfun(@(s) s.id, circuit.outputs, 'UniformOutput', false)}, 'counters', {counters}, ...
    'table', dw.exercise.truthTable(circuit).valid, 'build', false, 'test', struct(), 'faulty', [], ...
    'free', false, 'blocks', {{}});
end
