function circuit = buildCircuit(inputs, equations, title)
%BUILDCIRCUIT Circuit from equations (same rules and coordinates as logic.js).
%   Inputs left, then one column per logic level. NOT of an input is shared and
%   sits below the input line; equal sub-expressions are built once; XOR is built
%   from AND, OR and NOT; gates with more than four operands are cascaded.
%   Layout variants (gap between gates, extra lanes) are tried until every wire
%   can be drawn; the first without failures wins, else the one with fewest.
if nargin < 3, title = ''; end
variants = [1 2; 2 2; 1 4; 2 4; 3 3];
best = [];
bestFailed = Inf;
for v = 1:size(variants, 1)
    c = place(inputs, equations, title, variants(v, 1), variants(v, 2));
    if numel(c.blocks) > 60
        circuit = c;
        return
    end
    geo = dw.draw.layout(c);
    failed = sum(geo.failed);
    if failed < bestFailed
        best = c;
        bestFailed = failed;
    end
    if failed == 0, break, end
end
circuit = best;
end

function circuit = place(inputs, equations, title, gap, extra)
MAXG = 4;
TERMINAL_W = 2.5;
BLOCK_W = 3;
nodes = containers.Map('KeyType', 'char', 'ValueType', 'any');
order = {};
constKeys = {};

    function kA = add(ndA)
        if ~isKey(nodes, ndA.key)
            nodes(ndA.key) = ndA;
            order{end + 1} = ndA.key;
        end
        kA = ndA.key;
    end

    % nested helpers use their own variable names: names shared with the main
    % function would be one variable (and recursion would overwrite them)
    function kG = gate(typeG, kidsG)
        while numel(kidsG) > MAXG
            headG = kidsG(1:MAXG);
            kkG = add(struct('key', [typeG '(' strjoin(headG, ',') ')'], 'kind', 'gate', 'type', typeG, ...
                'children', {headG}, 'value', 0));
            kidsG = [{kkG}, kidsG(MAXG + 1:end)];
        end
        kG = add(struct('key', [typeG '(' strjoin(kidsG, ',') ')'], 'kind', 'gate', 'type', typeG, ...
            'children', {kidsG}, 'value', 0));
    end

    function kV = visit(astV)
        switch astV.op
            case 'var'
                kV = ['v:' astV.name];
            case 'const'
                kV = sprintf('c:%d', astV.value);
                if ~isKey(nodes, kV)
                    add(struct('key', kV, 'kind', 'const', 'type', '', 'children', {{}}, 'value', astV.value));
                    constKeys{end + 1} = kV;
                end
            case 'not'
                kV = gate('not', {visit(astV.args{1})});
            otherwise
                ksV = cell(1, numel(astV.args));
                for aV = 1:numel(astV.args)
                    ksV{aV} = visit(astV.args{aV});
                end
                kV = gate(astV.op, ksV);
        end
    end

nEq = numel(equations);
outSrc = cell(1, nEq);
for e = 1:nEq
    outSrc{e} = visit(expandXor(equations(e).ast));
end

circuit = struct('format', 'digital-werkstatt/1', 'title', title, 'inputs', {{}}, 'outputs', {{}}, ...
    'blocks', {{}}, 'wires', {{}}, 'probes', {{}}, 'stimulus', struct());
pos = containers.Map('KeyType', 'char', 'ValueType', 'any');
isInputNot = @(k) isKey(nodes, k) && strcmp(nodes(k).kind, 'gate') && strcmp(nodes(k).type, 'not') ...
    && startsWith(nodes(k).children{1}, 'v:');
hasInputNot = any(cellfun(isInputNot, order));
if hasInputNot, pitch = 4; else, pitch = 3; end
nIn = numel(inputs);
for i = 1:nIn
    y = 2 + pitch * (i - 1);
    circuit.inputs{end + 1} = struct('id', sprintf('I%d', i), 'name', inputs{i}, 'type', 'switch', 'x', 0, 'y', y);
    pos(['v:' inputs{i}]) = struct('id', sprintf('I%d', i), 'pinY', y, 'level', 0);
end
constKeys = sort(constKeys);
for i = 1:numel(constKeys)
    y = 2 + pitch * (nIn + i - 1);
    id = sprintf('I%d', nIn + i);
    value = nodes(constKeys{i}).value;
    circuit.inputs{end + 1} = struct('id', id, 'name', sprintf('%d', value), 'type', 'const', 'value', value, 'x', 0, 'y', y);
    pos(constKeys{i}) = struct('id', id, 'pinY', y, 'level', 0);
end

level = containers.Map('KeyType', 'char', 'ValueType', 'double');
    function LL = levelOf(kL)
        if isKey(pos, kL)
            LL = 0;
            return
        end
        if ~isKey(level, kL)
            chL = nodes(kL).children;
            mL = 0;
            for cL = 1:numel(chL)
                mL = max(mL, levelOf(chL{cL}));
            end
            LL = 1 + mL;
            if isInputNot(kL)
                LL = 1;
            elseif hasInputNot
                LL = max(LL, 2);
            end
            level(kL) = LL;
        end
        LL = level(kL);
    end

gates = order(cellfun(@(k) strcmp(nodes(k).kind, 'gate'), order));
for g = 1:numel(gates)
    levelOf(gates{g});
end
maxLevel = 0;
for g = 1:numel(gates)
    maxLevel = max(maxLevel, level(gates{g}));
end

% highest level that uses each source (outputs: Inf)
consumers = containers.Map('KeyType', 'char', 'ValueType', 'double');
    function use(srcU, levelU)
        if isKey(consumers, srcU)
            consumers(srcU) = max(consumers(srcU), levelU);
        else
            consumers(srcU) = levelU;
        end
    end
for g = 1:numel(gates)
    ch = nodes(gates{g}).children;
    for c = 1:numel(ch)
        use(ch{c}, level(gates{g}));
    end
end
for e = 1:nEq
    use(outSrc{e}, Inf);
end

right = TERMINAL_W;
blocksByLevel = cell(1, maxLevel);
for L = 1:maxLevel
    col = gates(cellfun(@(k) level(k) == L, gates));
    sources = {};
    for c = 1:numel(col)
        sources = [sources, nodes(col{c}).children]; %#ok<AGROW>
    end
    x = ceil(right + max(4, numel(unique(sources)) + extra));
    busy = [];
    srcKeys = keys(consumers);
    for s = 1:numel(srcKeys)
        if isKey(pos, srcKeys{s}) && consumers(srcKeys{s}) >= L
            busy(end + 1) = pos(srcKeys{s}).pinY; %#ok<AGROW>
        end
    end
    nC = numel(col);
    bary = zeros(1, nC);
    pinsOf = cell(1, nC);
    for c = 1:nC
        ch = nodes(col{c}).children;
        total = 0;
        ys = zeros(1, numel(ch));
        for j = 1:numel(ch)
            ys(j) = pos(ch{j}).pinY;
            total = total + ys(j);
        end
        bary(c) = total / numel(ch);
        [~, perm] = sortrows([ys(:), (1:numel(ch)).']);
        pinsOf{c} = ch(perm);
    end
    [~, sorted] = sortrows([bary(:), (1:nC).']);
    bottom = -Inf;
    for c = sorted.'
        k = col{c};
        pins = pinsOf{c};
        nP = numel(pins);
        h = max(nP, 1) + 1;
        if bottom == -Inf, lo = 1; else, lo = max(1, bottom + gap); end
        if isInputNot(k)
            y = max(lo, bary(c) + 1);
        else
            base = floor(bary(c) - (nP + 1) / 2 + 0.5);
            bestScore = Inf;
            start = max(lo, base - 2);
            for cand = start:start + 6
                score = abs(cand - base);
                for j = 1:nP
                    row = cand + j;
                    if pos(pins{j}).pinY == row
                        score = score - 2;
                    elseif any(busy == row)
                        score = score + 20;
                    end
                end
                if score < bestScore
                    bestScore = score;
                    y = cand;
                end
            end
        end
        bottom = y + h;
        pos(k) = struct('id', '', 'pinY', y + 1, 'level', L, 'x', x, 'y', y, 'h', h, 'pins', {pins});
    end
    ys = cellfun(@(k) pos(k).y, col);
    [~, byY] = sort(ys);
    blocksByLevel{L} = col(byY);
    right = x + BLOCK_W;
end

nb = 0;
for L = 1:maxLevel
    for c = 1:numel(blocksByLevel{L})
        k = blocksByLevel{L}{c};
        nb = nb + 1;
        p = pos(k);
        p.id = sprintf('B%d', nb);
        pos(k) = p;
        nd = nodes(k);
        if ~strcmp(nd.type, 'not') && numel(nd.children) ~= 2
            blk = struct('id', p.id, 'type', nd.type, 'inputs', numel(nd.children), 'x', p.x, 'y', p.y);
        else
            blk = struct('id', p.id, 'type', nd.type, 'x', p.x, 'y', p.y);
        end
        circuit.blocks{end + 1} = blk;
    end
end
for L = 1:maxLevel
    for c = 1:numel(blocksByLevel{L})
        p = pos(blocksByLevel{L}{c});
        for j = 1:numel(p.pins)
            circuit.wires{end + 1} = struct('from', pos(p.pins{j}).id, 'to', sprintf('%s.%d', p.id, j));
        end
    end
end
xOut = ceil(right + max(4, nEq + 3));
srcY = cellfun(@(k) pos(k).pinY, outSrc);
[~, byY] = sortrows([srcY(:), (1:nEq).']);
outY = zeros(1, nEq);
lastY = -Inf;
for j = byY.'
    outY(j) = max(srcY(j), lastY + 2);
    lastY = outY(j);
end
for j = 1:nEq
    circuit.outputs{end + 1} = struct('id', sprintf('Q%d', j), 'name', equations(j).name, 'x', xOut, 'y', outY(j));
    circuit.wires{end + 1} = struct('from', pos(outSrc{j}).id, 'to', sprintf('Q%d', j));
end
circuit.stimulus = dw.logic.countingStimulus(nIn);
circuit.steps = 2 ^ nIn;
end

function ast = expandXor(ast)
if any(strcmp(ast.op, {'var', 'const'})), return, end
args = cellfun(@expandXor, ast.args, 'UniformOutput', false);
switch ast.op
    case 'xor'
        a = args{1};
        b = args{2};
        ast = dw.logic.nary('or', {dw.logic.nary('and', {a, dw.logic.node('not', {b})}), ...
            dw.logic.nary('and', {dw.logic.node('not', {a}), b})});
    case 'not'
        ast = dw.logic.node('not', args);
    otherwise
        ast = dw.logic.nary(ast.op, args);
end
end
