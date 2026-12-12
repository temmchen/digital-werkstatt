function def = orGate()
%ORGATE Block definition: OR with 2-4 inputs (IEC 60617 symbol ">=1").
def = struct();
def.type = 'or';
def.category = 'gate';
def.symbol = '≥1';
def.params = struct( ...
    'name',    {'inputs', 'negated'}, ...
    'kind',    {'int', 'pins'}, ...
    'default', {2, []}, ...
    'min',     {2, []}, ...
    'max',     {4, []}, ...
    'choices', {{}, {}});
def.pins = @pins;
def.init = @(p) [];
def.eval = @evaluate;
def.expression = @(p, names) strjoin(names, ' ∨ ');
end

function [in, out] = pins(p)
in = arrayfun(@(i) sprintf('%d', i), 1:p.inputs, 'UniformOutput', false);
out = {'Q'};
end

function [out, state, forbidden] = evaluate(~, state, in, ~, ~)
out = any(in);
forbidden = false;
end
