function geo = layout(circuit)
%LAYOUT Geometry of a circuit diagram in grid units (x to the right, y downwards).
%   geo.inputs / geo.outputs / geo.blocks   element boxes and pin positions
%   geo.wires                               orthogonal polylines, one per wire
%   geo.dots                                junction dots (n-by-2)
%   geo.extent                              [xmin ymin xmax ymax]
%   Elements without x/y in the file are placed automatically (inputs left,
%   blocks in the middle, outputs right).
circuit = dw.io.normalizeCircuit(circuit);
reg = dw.sim.registry();
TERMINAL_W = 2.5;
BLOCK_W = 3;
STUB = 0.5;

pinOut = containers.Map('KeyType', 'char', 'ValueType', 'any');   % sources
pinIn = containers.Map('KeyType', 'char', 'ValueType', 'any');    % targets

nB = numel(circuit.blocks);
blocks = struct('id', cell(1, nB), 'type', [], 'def', [], 'p', [], 'x', [], 'y', [], 'w', [], 'h', [], ...
    'inPins', [], 'outPins', [], 'neg', []);
autoY = 1;
maxX = 6;
for b = 1:nB
    blk = circuit.blocks{b};
    def = reg.(blk.type);
    p = dw.sim.blockParams(def, blk);
    [inPins, outPins] = def.pins(p);
    h = max(numel(inPins), numel(outPins)) + 1;
    if isfield(blk, 'x') && ~isempty(blk.x) && isfield(blk, 'y') && ~isempty(blk.y)
        x = blk.x;
        y = blk.y;
    else
        x = 7;
        y = autoY;
    end
    autoY = max(autoY, y + h + 1);
    maxX = max(maxX, x);
    neg = false(1, numel(inPins));
    if isfield(p, 'negated')
        neg(p.negated(p.negated <= numel(inPins))) = true;
    end
    blocks(b) = struct('id', blk.id, 'type', blk.type, 'def', def, 'p', p, 'x', x, 'y', y, ...
        'w', BLOCK_W, 'h', h, 'inPins', {inPins}, 'outPins', {outPins}, 'neg', neg);
    for j = 1:numel(inPins)
        pinIn([blk.id '.' inPins{j}]) = [x - STUB, y + j];
    end
    for j = 1:numel(outPins)
        pinOut([blk.id '.' outPins{j}]) = [x + BLOCK_W + STUB, y + j];
    end
    pinOut(blk.id) = [x + BLOCK_W + STUB, y + 1];
end

nI = numel(circuit.inputs);
inputs = struct('id', cell(1, nI), 'name', [], 'type', [], 'x', [], 'y', [], 'w', []);
for i = 1:nI
    in = circuit.inputs{i};
    if isfield(in, 'x') && ~isempty(in.x) && isfield(in, 'y') && ~isempty(in.y)
        x = in.x;
        y = in.y;
    else
        x = 0;
        y = 2 + 3 * (i - 1);
    end
    inputs(i) = struct('id', in.id, 'name', in.name, 'type', in.type, 'x', x, 'y', y, 'w', TERMINAL_W);
    pinOut(in.id) = [x + TERMINAL_W, y];
end

nO = numel(circuit.outputs);
outputs = struct('id', cell(1, nO), 'name', [], 'x', [], 'y', [], 'w', []);
for i = 1:nO
    out = circuit.outputs{i};
    if isfield(out, 'x') && ~isempty(out.x) && isfield(out, 'y') && ~isempty(out.y)
        x = out.x;
        y = out.y;
    else
        x = maxX + BLOCK_W + 4;
        y = 2 + 3 * (i - 1);
    end
    outputs(i) = struct('id', out.id, 'name', out.name, 'x', x, 'y', y, 'w', TERMINAL_W);
    pinIn(out.id) = [x, y];
end

% extent of the elements (wires may add to it)
xs = [[inputs.x] - 1.3, [outputs.x] + TERMINAL_W + 1.3, [blocks.x] - STUB, [blocks.x] + BLOCK_W + STUB];
ys = [[inputs.y] - 0.5, [inputs.y] + 0.5, [outputs.y] - 0.5, [outputs.y] + 0.5, [blocks.y] - 0.7, [blocks.y] + [blocks.h]];
if isempty(xs)
    xs = [0 10];
    ys = [0 5];
end
bottom = max(ys);

% channel slots: sources that start at the same x get their own vertical channel
sources = cellfun(@(w) w.from, circuit.wires, 'UniformOutput', false);
[uniqueSources, ~, sourceOf] = unique(sources, 'stable');
slot = zeros(1, numel(uniqueSources));
startPos = zeros(numel(uniqueSources), 2);
for s = 1:numel(uniqueSources)
    if isKey(pinOut, uniqueSources{s})
        startPos(s, :) = pinOut(uniqueSources{s});
    end
end
for s = 1:numel(uniqueSources)
    same = find(abs(startPos(:, 1) - startPos(s, 1)) < 0.01);
    [~, order] = sort(startPos(same, 2));
    slot(s) = find(same(order) == s) - 1;
end

wires = cell(1, numel(circuit.wires));
lane = 0;
for w = 1:numel(circuit.wires)
    wire = circuit.wires{w};
    if ~isKey(pinOut, wire.from) || ~isKey(pinIn, wire.to)
        wires{w} = zeros(0, 2);
        continue
    end
    a = pinOut(wire.from);
    b = pinIn(wire.to);
    s = sourceOf(w);
    if b(1) >= a(1) + 0.5
        if abs(a(2) - b(2)) < 0.01
            path = [a; b];
        else
            xc = min(a(1) + 0.75 * (slot(s) + 1), b(1) - 0.25);
            path = [a; xc, a(2); xc, b(2); b];
        end
    else
        % feedback: around the bottom of the diagram
        lane = lane + 1;
        yl = bottom + 0.5 + 0.5 * lane;
        xr = a(1) + 0.5 + 0.25 * lane;
        xl = b(1) - 0.5 - 0.25 * lane;
        path = [a; xr, a(2); xr, yl; xl, yl; xl, b(2); b];
    end
    wires{w} = path;
end

% junction dots: points of one net from which wire runs in three or more directions
dots = zeros(0, 2);
for s = 1:numel(uniqueSources)
    segs = zeros(0, 4);
    for w = find(sourceOf(:).' == s)
        path = wires{w};
        for i = 1:size(path, 1) - 1
            segs(end + 1, :) = [path(i, :), path(i + 1, :)]; %#ok<AGROW>
        end
    end
    if size(segs, 1) < 3
        continue
    end
    points = unique([segs(:, 1:2); segs(:, 3:4)], 'rows');
    for i = 1:size(points, 1)
        pt = points(i, :);
        dirs = false(1, 4);
        for j = 1:size(segs, 1)
            x1 = min(segs(j, [1 3])); x2 = max(segs(j, [1 3]));
            y1 = min(segs(j, [2 4])); y2 = max(segs(j, [2 4]));
            if abs(y1 - y2) < 1e-9 && abs(pt(2) - y1) < 1e-9
                dirs(1) = dirs(1) || (x1 < pt(1) - 1e-9 && x2 >= pt(1) - 1e-9);
                dirs(2) = dirs(2) || (x2 > pt(1) + 1e-9 && x1 <= pt(1) + 1e-9);
            elseif abs(x1 - x2) < 1e-9 && abs(pt(1) - x1) < 1e-9
                dirs(3) = dirs(3) || (y1 < pt(2) - 1e-9 && y2 >= pt(2) - 1e-9);
                dirs(4) = dirs(4) || (y2 > pt(2) + 1e-9 && y1 <= pt(2) + 1e-9);
            end
        end
        if nnz(dirs) >= 3
            dots(end + 1, :) = pt; %#ok<AGROW>
        end
    end
end

allWire = vertcat(wires{:}, zeros(0, 2));
geo = struct();
geo.inputs = inputs;
geo.outputs = outputs;
geo.blocks = blocks;
geo.wires = wires;
geo.dots = dots;
geo.extent = [min([xs, allWire(:, 1).']) - 0.3, min([ys, allWire(:, 2).']) - 0.3, ...
    max([xs, allWire(:, 1).']) + 0.3, max([ys, allWire(:, 2).']) + 0.4];
end
