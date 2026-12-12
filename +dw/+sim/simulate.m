function result = simulate(circuit, stimulus, nSteps)
%SIMULATE Batch simulation of a circuit.
%   result = dw.sim.simulate(circuit)             uses circuit.stimulus
%   result = dw.sim.simulate(circuit, stimulus)   stimulus.I1 = '0100...'
%   result = dw.sim.simulate(circuit, stimulus, nSteps)
%
%   result.steps      number of steps N (k = 0 ... N-1)
%   result.sigNames   names of all signals ('I1', 'B1.Q', ...)
%   result.matrix     N-by-nSig logical matrix of the stable values
%   result.unstable   1-by-N logical
%   result.unstableSig N-by-nSig logical: signals that did not settle
%   result.forbidden  N-by-nB logical
%   result.counters   N-by-nB (NaN for blocks that are no counters)
%   result.traces     ordered traces for the timing diagram
%   result.net        compiled net
net = dw.sim.compile(circuit);
circuit = net.circuit;
if nargin < 2 || isempty(stimulus) || (isstruct(stimulus) && isempty(fieldnames(stimulus)))
    % no patterns given (also an empty struct, as {} in JavaScript): use the circuit's own
    stimulus = circuit.stimulus;
end
patterns = cell(1, net.nIn);
longest = 0;
for i = 1:net.nIn
    id = net.inputs{i}.id;
    patterns{i} = '';
    if isfield(stimulus, id)
        patterns{i} = char(stimulus.(id));
    end
    longest = max(longest, numel(patterns{i}));
end
if nargin < 3 || isempty(nSteps)
    if isfield(circuit, 'steps') && ~isempty(circuit.steps)
        nSteps = circuit.steps;
    elseif longest > 0
        nSteps = longest;
    else
        nSteps = 16;
    end
end

matrix = false(nSteps, net.nSig);
unstable = false(1, nSteps);
unstableSig = false(nSteps, net.nSig);
forbidden = false(nSteps, net.nB);
counters = nan(nSteps, net.nB);
state = dw.sim.reset(net);
levels = false(1, net.nIn);
for k = 0:nSteps - 1
    for i = 1:net.nIn
        levels(i) = dw.sim.inputLevel(net.inputs{i}, patterns{i}, k);
    end
    [state, rec] = dw.sim.step(net, state, levels);
    matrix(k + 1, :) = rec.sig;
    unstable(k + 1) = rec.unstable;
    unstableSig(k + 1, :) = rec.unstableSig;
    forbidden(k + 1, :) = rec.forbidden;
    counters(k + 1, :) = rec.count;
end

result = struct();
result.steps = nSteps;
result.sigNames = net.sigNames;
result.matrix = matrix;
result.unstable = unstable;
result.unstableSig = unstableSig;
result.forbidden = forbidden;
result.counters = counters;
result.net = net;
result.state = state;
result.traces = dw.sim.buildTraces(net, matrix, unstableSig, forbidden, counters);
end
