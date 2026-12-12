function net = compile(circuit)
%COMPILE Translate a circuit into the index-based net used by step and simulate.
%   Signals are numbered: first the inputs I1..., then every block output
%   in block order. Open block inputs get index 0 and count as 0.
%   A negated block input is an inverter of its own: it becomes a hidden
%   NOT block (id "B2.~2") with its own delta delay, so a negated input
%   behaves exactly like a separately drawn NOT block.
circuit = dw.io.normalizeCircuit(circuit);
reg = dw.sim.registry();

net = struct();
net.circuit = circuit;
net.inputs = circuit.inputs;
net.nIn = numel(circuit.inputs);
names = cellfun(@(s) s.id, circuit.inputs, 'UniformOutput', false);
index = containers.Map('KeyType', 'char', 'ValueType', 'double');
for i = 1:net.nIn
    index(names{i}) = i;
end

nB = numel(circuit.blocks);
blocks = struct('id', cell(1, nB), 'type', [], 'category', [], 'p', [], 'eval', [], ...
    'init', [], 'inPins', [], 'outPins', [], 'inIdx', [], 'neg', [], 'outIdx', []);
for b = 1:nB
    blk = circuit.blocks{b};
    if ~isfield(reg, blk.type)
        error('dw:sim:unknownBlock', 'Unknown block type "%s" (block %s).', blk.type, blk.id);
    end
    def = reg.(blk.type);
    p = dw.sim.blockParams(def, blk);
    [inPins, outPins] = def.pins(p);
    blocks(b).id = blk.id;
    blocks(b).type = blk.type;
    blocks(b).category = def.category;
    blocks(b).p = p;
    blocks(b).eval = def.eval;
    blocks(b).init = def.init;
    blocks(b).inPins = inPins;
    blocks(b).outPins = outPins;
    blocks(b).inIdx = zeros(1, numel(inPins));
    neg = false(1, numel(inPins));
    if isfield(p, 'negated') && ~isempty(p.negated)
        neg(p.negated(p.negated >= 1 & p.negated <= numel(inPins))) = true;
    end
    blocks(b).neg = neg;
    first = numel(names) + 1;
    for j = 1:numel(outPins)
        names{end + 1} = [blk.id '.' outPins{j}]; %#ok<AGROW>
        index(names{end}) = numel(names);
    end
    blocks(b).outIdx = first:numel(names);
    index(blk.id) = first;                       % "B1" is short for the first output
end

blockIndex = containers.Map('KeyType', 'char', 'ValueType', 'double');
for b = 1:nB
    blockIndex(blocks(b).id) = b;
end

nOut = numel(circuit.outputs);
outSrc = zeros(1, nOut);
outIds = cellfun(@(s) s.id, circuit.outputs, 'UniformOutput', false);
for w = 1:numel(circuit.wires)
    wire = circuit.wires{w};
    if ~isKey(index, wire.from)
        error('dw:sim:badWire', 'Wire source "%s" does not exist.', wire.from);
    end
    src = index(wire.from);
    parts = strsplit(wire.to, '.');
    if numel(parts) == 1
        j = find(strcmp(outIds, parts{1}), 1);
        if isempty(j)
            error('dw:sim:badWire', 'Wire target "%s" does not exist.', wire.to);
        end
        outSrc(j) = src;
    else
        if ~isKey(blockIndex, parts{1})
            error('dw:sim:badWire', 'Wire target "%s" does not exist.', wire.to);
        end
        b = blockIndex(parts{1});
        pin = find(strcmp(blocks(b).inPins, parts{2}), 1);
        if isempty(pin)
            error('dw:sim:badWire', 'Wire target "%s" does not exist.', wire.to);
        end
        blocks(b).inIdx(pin) = src;
    end
end

% negated inputs become hidden inverters
nVisible = nB;
notDef = reg.not;
for b = 1:nVisible
    for pin = find(blocks(b).neg)
        hidden = blocks(b);
        hidden.id = sprintf('%s.~%s', blocks(b).id, blocks(b).inPins{pin});
        hidden.type = 'not';
        hidden.category = 'hidden';
        hidden.p = struct();
        hidden.eval = notDef.eval;
        hidden.init = notDef.init;
        hidden.inPins = {'1'};
        hidden.outPins = {'Q'};
        hidden.inIdx = blocks(b).inIdx(pin);
        hidden.neg = false;
        names{end + 1} = hidden.id; %#ok<AGROW>
        hidden.outIdx = numel(names);
        blocks(end + 1) = hidden; %#ok<AGROW>
        blocks(b).inIdx(pin) = hidden.outIdx;
    end
end
nB = numel(blocks);

probeSrc = zeros(1, numel(circuit.probes));
for i = 1:numel(circuit.probes)
    if isKey(index, circuit.probes{i}.source)
        probeSrc(i) = index(circuit.probes{i}.source);
    end
end

open = {};
for b = 1:nB
    if strcmp(blocks(b).category, 'hidden')
        if blocks(b).inIdx == 0
            open{end + 1} = strrep(blocks(b).id, '.~', '.'); %#ok<AGROW>
        end
        continue
    end
    for j = find(blocks(b).inIdx == 0)
        open{end + 1} = [blocks(b).id '.' blocks(b).inPins{j}]; %#ok<AGROW>
    end
end
for j = find(outSrc == 0)
    open{end + 1} = outIds{j}; %#ok<AGROW>
end

net.blocks = blocks;
net.nB = nB;
net.nVisible = nVisible;
net.sigNames = names;
net.nSig = numel(names);
net.index = index;
net.outSrc = outSrc;
net.probeSrc = probeSrc;
net.open = open;
end
