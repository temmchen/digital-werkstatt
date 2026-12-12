function str = signalString(result, name)
%SIGNALSTRING Values of one signal as a string of '0'/'1'.
%   name is an input or output id ('I1', 'Q1'), a probe id or a block pin ('B1.Q').
net = result.net;
idx = find(strcmp(cellfun(@(s) s.id, net.circuit.outputs, 'UniformOutput', false), name), 1);
if ~isempty(idx)
    src = net.outSrc(idx);
elseif isKey(net.index, name)
    src = net.index(name);
else
    idx = find(strcmp(cellfun(@(s) s.id, net.circuit.probes, 'UniformOutput', false), name), 1);
    if isempty(idx)
        error('dw:sim:unknownSignal', 'Unknown signal "%s".', name);
    end
    src = net.probeSrc(idx);
end
if src == 0
    str = repmat('0', 1, result.steps);
else
    str = char('0' + result.matrix(:, src).');
end
end
