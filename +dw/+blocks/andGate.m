function def = andGate()
%ANDGATE Block definition: AND with 2-4 inputs (IEC 60617 symbol "&").
def = struct();
def.type = 'and';
def.category = 'gate';
def.symbol = '&';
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
def.expression = @(p, names) strjoin(names, ' ∧ ');
end

function [in, out] = pins(p)
in = arrayfun(@(i) sprintf('%d', i), 1:p.inputs, 'UniformOutput', false);
out = {'Q'};
end

function [out, state, forbidden] = evaluate(~, state, in, ~, ~)
out = all(in);
forbidden = false;
end
