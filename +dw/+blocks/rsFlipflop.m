function def = rsFlipflop()
%RSFLIPFLOP Block definition: level-controlled RS flip-flop.
%   priority = 'reset' (default), 'set' or 'none'. With 'none', S = R = 1
%   gives Q = NQ = 0 and the step is flagged as a forbidden state.
def = struct();
def.type = 'rs';
def.category = 'flipflop';
def.symbol = '';
def.params = struct( ...
    'name',    {'priority'}, ...
    'kind',    {'enum'}, ...
    'default', {'reset'}, ...
    'min',     {[]}, ...
    'max',     {[]}, ...
    'choices', {{'reset', 'set', 'none'}});
def.pins = @pins;
def.init = @(p) 0;
def.eval = @evaluate;
def.expression = [];
end

function [in, out] = pins(~)
in = {'S', 'R'};
out = {'Q', 'NQ'};
end

function [out, state, forbidden] = evaluate(p, state, in, ~, ~)
s = in(1);
r = in(2);
forbidden = false;
if s && r
    switch p.priority
        case 'set'
            state = 1;
        case 'none'
            state = 0;
            forbidden = true;
            out = [false, false];
            return
        otherwise
            state = 0;
    end
elseif s
    state = 1;
elseif r
    state = 0;
end
out = [state == 1, state ~= 1];
end
