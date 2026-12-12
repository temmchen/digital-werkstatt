function def = notGate()
%NOTGATE Block definition: inverter (IEC 60617 symbol "1" with negation circle).
def = struct();
def.type = 'not';
def.category = 'gate';
def.symbol = '1';
def.params = struct('name', {}, 'kind', {}, 'default', {}, 'min', {}, 'max', {}, 'choices', {});
def.pins = @pins;
def.init = @(p) [];
def.eval = @evaluate;
def.expression = @(p, names) ['¬' names{1}];
end

function [in, out] = pins(~)
in = {'1'};
out = {'Q'};
end

function [out, state, forbidden] = evaluate(~, state, in, ~, ~)
out = ~in(1);
forbidden = false;
end
