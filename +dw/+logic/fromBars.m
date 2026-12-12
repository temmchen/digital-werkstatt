function out = fromBars(text)
%FROMBARS Input with bars to "¬": every character carries as many bars as combining
%   overlines (U+0305) or macrons (U+0304) follow it. "A̅ ∧ B" -> "¬(A) ∧ B",
%   "A̅ ̅∧̅ ̅B̅" -> "¬(A ∧ B)". Same rules as fromBars in web/js/core/notation.js.
s = char(text);
isBar = @(c) c == char(773) || c == char(772);
if ~any(s == char(773) | s == char(772))
    out = s;
    return
end
out = '';
level = 0;
i = 1;
while i <= numel(s)
    c = s(i);
    n = 0;
    j = i + 1;
    while j <= numel(s) && isBar(s(j))
        n = n + 1;
        j = j + 1;
    end
    if isBar(c)
        i = j;
        continue
    end
    if c == newline || c == ';'
        n = 0;
    end
    if n > level
        out = [out repmat('¬(', 1, n - level)]; %#ok<AGROW>
    else
        out = [out repmat(')', 1, level - n)]; %#ok<AGROW>
    end
    level = n;
    out = [out c]; %#ok<AGROW>
    i = j;
end
out = [out repmat(')', 1, level)];
end
