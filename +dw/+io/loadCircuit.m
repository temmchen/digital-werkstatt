function circuit = loadCircuit(file)
%LOADCIRCUIT Read a circuit file (JSON, format "digital-werkstatt/1").
%   An exercise file is accepted too; its circuit is returned with the
%   exercise stimulus attached.
data = jsondecode(fileread(file));
if isfield(data, 'circuit')
    circuit = data.circuit;
    if isfield(data, 'stimulus')
        circuit.stimulus = data.stimulus;
    end
else
    circuit = data;
end
circuit = dw.io.normalizeCircuit(circuit);
end
