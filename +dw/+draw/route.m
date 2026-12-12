function [paths, failed] = route(inputs, outputs, blocks, wires, pinOut, pinIn)
%ROUTE Orthogonal wire routing on a half-unit grid (same algorithm as web/js/core/route.js).
%   Wires are routed one after the other in file order with a shortest-path
%   search. Element bodies are obstacles. Wires of the same source share
%   their path (a branch starts anywhere on the routed net); wires of
%   different sources never run on top of each other and may only cross at
%   right angles. Costs (integers): step 10, step on the own net 2,
%   turn 30, crossing 20. Ties are broken by a fixed order, so the result
%   is deterministic.
%   paths{w}: n-by-2 polyline from the branch point to the target pin.
%   failed(w): no route found (a straight fallback line is returned).
H = 0.5;
MARGIN = 2;
TW = 2.5;
nW = numel(wires);
paths = cell(1, nW);
failed = false(1, nW);

xs = [[inputs.x] - 1.5, [outputs.x] + TW + 1.5, [blocks.x] - 0.5, [blocks.x] + 3.5];
ys = [[inputs.y] - 0.5, [inputs.y] + 0.5, [outputs.y] - 0.5, [outputs.y] + 0.5, [blocks.y] - 1, [blocks.y] + [blocks.h]];
if isempty(xs)
    return
end
x0 = floor(min(xs)) - MARGIN;
y0 = floor(min(ys)) - MARGIN;
NX = round((ceil(max(xs)) + MARGIN - x0) / H) + 1;
NY = round((ceil(max(ys)) + MARGIN - y0) / H) + 1;
N = NX * NY;
ixOf = @(x) round((x - x0) / H) + 1;
iyOf = @(y) round((y - y0) / H) + 1;

blocked = false(NX, NY);
    function block(xa, xb, ya, yb)
        blocked(max(1, ixOf(xa)):min(NX, ixOf(xb)), max(1, iyOf(ya)):min(NY, iyOf(yb))) = true;
    end
for i = 1:numel(inputs)
    block(inputs(i).x - 1.5, inputs(i).x + TW, inputs(i).y - 0.5, inputs(i).y + 0.5);
end
for i = 1:numel(outputs)
    block(outputs(i).x, outputs(i).x + TW + 1.5, outputs(i).y - 0.5, outputs(i).y + 0.5);
end
for i = 1:numel(blocks)
    block(blocks(i).x - 0.5, blocks(i).x + 3.5, blocks(i).y - 1, blocks(i).y + blocks(i).h);
end

ownH = zeros(NX, NY);     % net that uses a horizontal run through the node
ownV = zeros(NX, NY);
netNodes = containers.Map('KeyType', 'char', 'ValueType', 'any');
netId = containers.Map('KeyType', 'char', 'ValueType', 'double');
DX = [1 -1 0 0];
DY = [0 0 1 -1];
OPP = [2 1 4 3];

for w = 1:nW
    wire = wires{w};
    if ~isKey(pinOut, wire.from) || ~isKey(pinIn, wire.to)
        paths{w} = zeros(0, 2);
        failed(w) = true;
        continue
    end
    a = pinOut(wire.from);
    b = pinIn(wire.to);
    key = sprintf('%g,%g', a(1), a(2));      % one net per source pin
    if ~isKey(netId, key)
        netId(key) = netId.Count + 1;
        netNodes(key) = (ixOf(a(1)) - 1) * NY + iyOf(a(2));
    end
    net = netId(key);
    target = (ixOf(b(1)) - 1) * NY + iyOf(b(2));

    % Dijkstra over states (node, incoming direction 1..4; 5 = start)
    dist = inf(N, 5);
    prev = zeros(N, 5);
    heapC = zeros(1, 256);
    heapS = zeros(1, 256);
    heapN = 0;
    starts = netNodes(key);
    for s = starts(:).'
        dist(s, 5) = 0;
        push(0, s + 4 * N);
    end
    found = 0;
    while heapN > 0
        [c, state] = pop();
        d = floor((state - 1) / N) + 1;
        n = state - (d - 1) * N;
        if c > dist(n, d)
            continue
        end
        if n == target
            found = state;
            break
        end
        ix = floor((n - 1) / NY) + 1;
        iy = n - (ix - 1) * NY;
        mustGoStraight = false;
        if d <= 4
            if d <= 2
                other = ownV(ix, iy);
            else
                other = ownH(ix, iy);
            end
            mustGoStraight = other ~= 0 && other ~= net;
        end
        for e = 1:4
            if d <= 4 && (e == OPP(d) || (mustGoStraight && e ~= d))
                continue
            end
            jx = ix + DX(e);
            jy = iy + DY(e);
            if jx < 1 || jx > NX || jy < 1 || jy > NY
                continue
            end
            m = (jx - 1) * NY + jy;
            if blocked(jx, jy) && m ~= target
                continue
            end
            if e <= 2
                o1 = ownH(ix, iy); o2 = ownH(jx, jy); cross = ownV(jx, jy);
            else
                o1 = ownV(ix, iy); o2 = ownV(jx, jy); cross = ownH(jx, jy);
            end
            if (o1 ~= 0 && o1 ~= net) || (o2 ~= 0 && o2 ~= net)
                continue
            end
            step = 10;
            if o1 == net && o2 == net
                step = 2;
            end
            if d <= 4 && e ~= d
                step = step + 30;
            end
            if cross ~= 0 && cross ~= net
                if m == target
                    continue
                end
                step = step + 20;
            end
            nc = c + step;
            if nc < dist(m, e)
                dist(m, e) = nc;
                prev(m, e) = state;
                push(nc, m + (e - 1) * N);
            end
        end
    end

    if found == 0
        paths{w} = [a; b];
        failed(w) = true;
        continue
    end
    % back-track
    nodes = [];
    state = found;
    while state ~= 0
        d = floor((state - 1) / N) + 1;
        n = state - (d - 1) * N;
        nodes(end + 1) = n; %#ok<AGROW>
        state = prev(n, d);
    end
    nodes = fliplr(nodes);
    ixs = floor((nodes - 1) / NY) + 1;
    iys = nodes - (ixs - 1) * NY;
    for i = 1:numel(nodes) - 1
        if iys(i) == iys(i + 1)
            ownH(ixs(i), iys(i)) = net;
            ownH(ixs(i + 1), iys(i + 1)) = net;
        else
            ownV(ixs(i), iys(i)) = net;
            ownV(ixs(i + 1), iys(i + 1)) = net;
        end
    end
    netNodes(key) = unique([starts(:).', nodes], 'stable');
    pts = [x0 + (ixs(:) - 1) * H, y0 + (iys(:) - 1) * H];
    % keep corners only
    keep = true(size(pts, 1), 1);
    for i = 2:size(pts, 1) - 1
        keep(i) = ~((pts(i - 1, 1) == pts(i, 1) && pts(i, 1) == pts(i + 1, 1)) || ...
            (pts(i - 1, 2) == pts(i, 2) && pts(i, 2) == pts(i + 1, 2)));
    end
    paths{w} = pts(keep, :);
end

    function push(c, s)
        heapN = heapN + 1;
        if heapN > numel(heapC)
            heapC(2 * end) = 0;
            heapS(2 * end) = 0;
        end
        i = heapN;
        while i > 1
            p = floor(i / 2);
            if heapC(p) < c || (heapC(p) == c && heapS(p) <= s)
                break
            end
            heapC(i) = heapC(p);
            heapS(i) = heapS(p);
            i = p;
        end
        heapC(i) = c;
        heapS(i) = s;
    end

    function [c, s] = pop()
        c = heapC(1);
        s = heapS(1);
        lc = heapC(heapN);
        ls = heapS(heapN);
        heapN = heapN - 1;
        i = 1;
        while true
            k = 2 * i;
            if k > heapN
                break
            end
            if k < heapN && (heapC(k + 1) < heapC(k) || (heapC(k + 1) == heapC(k) && heapS(k + 1) < heapS(k)))
                k = k + 1;
            end
            if lc < heapC(k) || (lc == heapC(k) && ls <= heapS(k))
                break
            end
            heapC(i) = heapC(k);
            heapS(i) = heapS(k);
            i = k;
        end
        if heapN > 0
            heapC(i) = lc;
            heapS(i) = ls;
        end
    end
end
