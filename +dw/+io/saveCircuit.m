function text = saveCircuit(circuit, file)
%SAVECIRCUIT Write a circuit as JSON (format "digital-werkstatt/1"); returns the JSON text.
%   The field order is fixed, so MATLAB and the web version write the same file.
circuit = dw.io.normalizeCircuit(circuit);
out = struct();
out.format = 'digital-werkstatt/1';
out.title = circuit.title;
lists = {'inputs', 'outputs', 'blocks', 'wires', 'probes'};
for i = 1:numel(lists)
    items = circuit.(lists{i});
    if isempty(items)
        out.(lists{i}) = {};
    else
        out.(lists{i}) = items;
    end
end
out.stimulus = circuit.stimulus;
if isfield(circuit, 'steps') && ~isempty(circuit.steps)
    out.steps = circuit.steps;
end
text = jsonencode(out, 'PrettyPrint', true);
% jsonencode writes a scalar where the format wants a list
text = regexprep(text, '("negated":\s*)(\d+)', '$1[$2]');
if nargin > 1 && ~isempty(file)
    fid = fopen(file, 'w', 'n', 'UTF-8');
    if fid < 0
        error('dw:io:cannotWrite', 'Cannot write "%s".', file);
    end
    cleanup = onCleanup(@() fclose(fid));
    fwrite(fid, unicode2native(text, 'UTF-8'), 'uint8');
end
end
