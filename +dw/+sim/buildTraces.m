function traces = buildTraces(net, matrix, unstableSig, forbidden, counters)
%BUILDTRACES Ordered traces for the timing diagram: inputs, probes, counter buses, outputs.
%   Each trace: id, name, label, group ('input'|'probe'|'output'), kind
%   ('bit'|'bus'), values (1-by-N), hatch (1-by-N logical: unstable or
%   forbidden), arrow ('' | 'rising' | 'falling' for clock signals), bits.
circuit = net.circuit;
nSteps = size(matrix, 1);
traces = struct('id', {}, 'name', {}, 'label', {}, 'group', {}, 'kind', {}, ...
    'values', {}, 'hatch', {}, 'arrow', {}, 'bits', {});

% which signal is the clock of a counter, and which signals belong to a forbidden flip-flop
arrow = repmat({''}, 1, net.nSig);
owner = zeros(1, net.nSig);
for b = 1:net.nB
    blk = net.blocks(b);
    owner(blk.outIdx) = b;
    if strcmp(blk.category, 'counter') && blk.inIdx(1) > 0
        arrow{blk.inIdx(1)} = blk.p.edge;
    end
end

    function add(id, name, group, kind, values, hatch, arrowKind, bits)
        t.id = id;
        t.name = name;
        if strcmp(id, name)
            t.label = id;
        else
            t.label = [id ' · ' name];
        end
        t.group = group;
        t.kind = kind;
        t.values = double(values(:).');
        t.hatch = logical(hatch(:).');
        t.arrow = arrowKind;
        t.bits = bits;
        traces(end + 1) = t;
    end

    function h = hatchOf(src)
        h = false(1, nSteps);
        if src > net.nIn
            h = unstableSig(:, src).';
            if owner(src) > 0
                h = h | forbidden(:, owner(src)).';
            end
        end
    end

for i = 1:net.nIn
    in = circuit.inputs{i};
    add(in.id, in.name, 'input', 'bit', matrix(:, i), false(1, nSteps), arrow{i}, 1);
end
for i = 1:numel(circuit.probes)
    pr = circuit.probes{i};
    src = net.probeSrc(i);
    if src > 0
        add(pr.id, pr.name, 'probe', 'bit', matrix(:, src), hatchOf(src), arrow{src}, 1);
    else
        add(pr.id, pr.name, 'probe', 'bit', zeros(1, nSteps), false(1, nSteps), '', 1);
    end
end
for b = 1:net.nB
    if strcmp(net.blocks(b).category, 'counter')
        add(net.blocks(b).id, 'Z', 'probe', 'bus', counters(:, b), any(unstableSig(:, net.blocks(b).outIdx), 2), '', net.blocks(b).p.bits);
    end
end
for i = 1:numel(circuit.outputs)
    out = circuit.outputs{i};
    src = net.outSrc(i);
    if src > 0
        add(out.id, out.name, 'output', 'bit', matrix(:, src), hatchOf(src), '', 1);
    else
        add(out.id, out.name, 'output', 'bit', zeros(1, nSteps), false(1, nSteps), '', 1);
    end
end
end
