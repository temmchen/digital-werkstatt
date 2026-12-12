function result = run(circuit, varargin)
%RUN Simulate a circuit with input patterns given by name or id.
%   r = dw.run(c, 'S', '0110000', 'R', '0001000')
%   r = dw.run(c, 'S', '0110000', 'Steps', 20)
%   r = dw.run(c)                       uses the patterns stored in the circuit
%   Inputs are named by their name ('S') or id ('I1'). A pattern is a string
%   of 0 and 1, one character per step k = 0, 1, 2, ... After its end a
%   switch keeps its level, a push-button returns to rest and a clock runs on.
%   See also dw.load, dw.show, dw.table.
if ischar(circuit) || isstring(circuit)
    circuit = dw.load(circuit);
end
circuit = dw.io.normalizeCircuit(circuit);
stimulus = circuit.stimulus;
steps = [];
ids = cellfun(@(s) s.id, circuit.inputs, 'UniformOutput', false);
names = cellfun(@(s) s.name, circuit.inputs, 'UniformOutput', false);
if mod(numel(varargin), 2) ~= 0
    error('dw:run:pairs', 'Give input names and patterns in pairs: dw.run(c, ''S'', ''0110'').');
end
given = false;
for i = 1:2:numel(varargin)
    key = char(varargin{i});
    value = varargin{i + 1};
    if strcmpi(key, 'Steps')
        steps = value;
        continue
    end
    k = find(strcmp(names, key) | strcmp(ids, key), 1);
    if isempty(k)
        error('dw:run:unknownInput', 'The circuit has no input "%s". Inputs: %s.', key, strjoin(names, ', '));
    end
    value = char(value);
    if any(value ~= '0' & value ~= '1')
        error('dw:run:badPattern', 'Pattern for %s may only contain 0 and 1.', key);
    end
    if ~given
        stimulus = struct();          % given patterns replace the stored ones
        given = true;
    end
    stimulus.(ids{k}) = value;
end
result = dw.sim.simulate(circuit, stimulus, steps);
end
