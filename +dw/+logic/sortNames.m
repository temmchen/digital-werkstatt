function names = sortNames(names)
%SORTNAMES Natural order: A, B, C … and S1, S2, S10 (prefix without case, then number).
for i = 2:numel(names)
    j = i;
    while j > 1 && compareNames(names{j}, names{j - 1}) < 0
        names([j - 1, j]) = names([j, j - 1]);
        j = j - 1;
    end
end
end

function c = compareNames(a, b)
[pa, na] = split(a);
[pb, nb] = split(b);
if ~strcmp(pa, pb)
    c = sign(strcmpOrder(pa, pb));
elseif na ~= nb
    c = sign(na - nb);
else
    c = sign(strcmpOrder(a, b));
end
end

function [prefix, num] = split(s)
tok = regexp(s, '^(.*?)(\d*)$', 'tokens', 'once');
prefix = lower(tok{1});
if isempty(tok{2}), num = -1; else, num = str2double(tok{2}); end
end

function c = strcmpOrder(a, b)
% character-code order as JavaScript compares strings
n = min(numel(a), numel(b));
d = find(double(a(1:n)) ~= double(b(1:n)), 1);
if ~isempty(d)
    c = double(a(d)) - double(b(d));
else
    c = numel(a) - numel(b);
end
end
