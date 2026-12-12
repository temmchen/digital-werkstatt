function circuit = normalizeCircuit(circuit)
%NORMALIZECIRCUIT Bring a decoded circuit into the canonical in-memory form.
%   Lists become row cell arrays of structs, optional parts get defaults.
%   The same rules are implemented in web/js/core/circuit.js.
if ~isfield(circuit, 'format')
    circuit.format = dw.version().format;
end
if ~strcmp(circuit.format, 'digital-werkstatt/1')
    error('dw:io:badFormat', 'Unsupported circuit format "%s".', circuit.format);
end
lists = {'inputs', 'outputs', 'blocks', 'wires', 'probes'};
for i = 1:numel(lists)
    name = lists{i};
    if isfield(circuit, name)
        circuit.(name) = dw.io.asCells(circuit.(name));
    else
        circuit.(name) = {};
    end
end
for i = 1:numel(circuit.inputs)
    in = circuit.inputs{i};
    if ~isfield(in, 'name') || isempty(in.name), in.name = in.id; end
    if ~isfield(in, 'type') || isempty(in.type), in.type = 'switch'; end
    circuit.inputs{i} = in;
end
for i = 1:numel(circuit.outputs)
    out = circuit.outputs{i};
    if ~isfield(out, 'name') || isempty(out.name), out.name = out.id; end
    circuit.outputs{i} = out;
end
for i = 1:numel(circuit.probes)
    pr = circuit.probes{i};
    if ~isfield(pr, 'name') || isempty(pr.name), pr.name = pr.id; end
    circuit.probes{i} = pr;
end
if ~isfield(circuit, 'title') || isempty(circuit.title)
    circuit.title = struct('de', '', 'fr', '');
elseif ischar(circuit.title) || isstring(circuit.title)
    circuit.title = struct('de', char(circuit.title), 'fr', char(circuit.title));
end
if ~isfield(circuit, 'stimulus') || isempty(circuit.stimulus)
    circuit.stimulus = struct();
end
% canonical field order, so that equal circuits compare equal
first = {'format', 'title', 'inputs', 'outputs', 'blocks', 'wires', 'probes', 'stimulus'};
names = fieldnames(circuit);
rest = names(~ismember(names, first));
circuit = orderfields(circuit, [first(:); rest(:)]);
end
