function s = barName(name)
%BARNAME Name with the combining bar over every character (Q -> Q̄).
bar = char(773);
name = char(name);
base = name(name ~= bar);
s = reshape([base; repmat(bar, 1, numel(base))], 1, []);
end
