function def = counterCore(type, direction)
%COUNTERCORE Shared definition of the up and the down counter.
%   Outputs Q0 (least significant bit) ... Q(n-1), optionally GE
%   ("count >= threshold"). R resets to the start value and wins over C.
def = struct();
def.type = type;
def.category = 'counter';
def.symbol = 'CTR';
def.direction = direction;
def.params = struct( ...
    'name',    {'bits', 'edge', 'start', 'modulo', 'threshold'}, ...
    'kind',    {'int', 'enum', 'int', 'optint', 'optint'}, ...
    'default', {4, 'rising', 0, [], []}, ...
    'min',     {1, [], 0, 2, 0}, ...
    'max',     {8, [], 255, 256, 255}, ...
    'choices', {{}, {'rising', 'falling'}, {}, {}, {}});
def.normalize = @normalize;
def.pins = @pins;
def.init = @(p) p.start;
def.eval = @(p, state, in, prev, allowEdge) evaluate(p, state, in, prev, allowEdge, direction);
def.expression = [];
end

function p = normalize(p)
full = 2 ^ p.bits;
if isempty(p.modulo) || p.modulo > full
    p.modulo = full;
end
p.start = mod(p.start, p.modulo);
end

function [in, out] = pins(p)
in = {'C', 'R'};
out = arrayfun(@(i) sprintf('Q%d', i), 0:p.bits - 1, 'UniformOutput', false);
if ~isempty(p.threshold)
    out{end + 1} = 'GE';
end
end

function [out, state, forbidden] = evaluate(p, state, in, prev, allowEdge, direction)
c = in(1);
r = in(2);
forbidden = false;
if r
    state = p.start;
elseif allowEdge
    if strcmp(p.edge, 'falling')
        active = prev(1) && ~c;
    else
        active = ~prev(1) && c;
    end
    if active
        state = mod(state + direction, p.modulo);
    end
end
out = bitget(state, 1:p.bits) > 0;
if ~isempty(p.threshold)
    out(end + 1) = state >= p.threshold;
end
end
