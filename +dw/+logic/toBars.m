function out = toBars(text, mode)
%TOBARS NOT in the input field as a bar, as written in class. Same rules as toBars/barAt
%   in web/js/core/notation.js:
%     "¬A", "!A", "~A", "A'"        -> A̅          ("¬S1" -> S̅1̅)
%     "¬(A ∨ B)", "(A ∨ B)'"        -> A̅∨̅B̅       (one bar over the bracket, brackets and spaces go)
%   dw.logic.toBars(text, 'last') bars the name or bracket at the end of the text
%   (the NOT button); without one it appends "¬". dw.logic.fromBars turns the bars back.
s = char(text);
[c, n] = units(s);
gone = false(size(c));
if nargin > 1 && strcmp(mode, 'last')
    k = numel(c);
    while k > 0 && c(k) == ' ', k = k - 1; end
    [ok, n, gone] = barBefore(c, n, gone, k);
    if ~ok
        out = dw.logic.toBars([s '¬']);
        return
    end
end
changed = true;
while changed
    changed = false;
    idx = find(~gone);
    for q = numel(idx):-1:1                    % prefix NOT, innermost first
        k = idx(q);
        if any(c(k) == '¬!~') && n(k) == 0 && q < numel(idx)
            v = idx(q + 1);
            if isName(c(v))
                e = q + 1;
                while e < numel(idx) && isName(c(idx(e + 1))), e = e + 1; end
                n(idx(q + 1:e)) = n(idx(q + 1:e)) + 1;
                gone(k) = true; changed = true; break
            elseif c(v) == '('
                e = closing(c(idx), q + 1);
                if e > 0
                    gone([k v idx(e)]) = true;
                    [n, gone] = barRange(c, n, gone, idx(q + 2:e - 1));
                    changed = true; break
                end
            end
        end
    end
    if changed, continue, end
    for q = 2:numel(idx)                        % postfix A', innermost first
        k = idx(q);
        if c(k) == '''' && n(k) == 0
            [ok, n, gone] = barBefore(c, n, gone, idx(q - 1));
            if ok, gone(k) = true; changed = true; break, end
        end
    end
end
out = '';
for k = find(~gone)
    out = [out c(k) repmat(char(773), 1, n(k))]; %#ok<AGROW>
end
end

function [c, n] = units(s)
c = '';
n = [];
i = 1;
while i <= numel(s)
    j = i + 1;
    m = 0;
    while j <= numel(s) && (s(j) == char(773) || s(j) == char(772)), m = m + 1; j = j + 1; end
    if s(i) ~= char(773) && s(i) ~= char(772)
        c(end + 1) = s(i); %#ok<AGROW>
        n(end + 1) = m; %#ok<AGROW>
    end
    i = j;
end
end

function tf = isName(ch)
tf = isstrprop(ch, 'alphanum') || ch == '_';
end

function [n, gone] = barRange(c, n, gone, list)
for k = list
    if c(k) == ' ', gone(k) = true; else, n(k) = n(k) + 1; end
end
end

function e = closing(c, k)
depth = 0;
e = -1;
for m = k:numel(c)
    if c(m) == '(', depth = depth + 1;
    elseif c(m) == ')'
        depth = depth - 1;
        if depth == 0, e = m; return, end
    end
end
end

function [ok, n, gone] = barBefore(c, n, gone, k)
% bar the name or bracket ending at unit k (k counts all units)
ok = false;
if k < 1 || gone(k), return, end
idx = find(~gone);
q = find(idx == k);
if isName(c(k))
    a = q;
    while a > 1 && isName(c(idx(a - 1))), a = a - 1; end
    n(idx(a:q)) = n(idx(a:q)) + 1;
    ok = true;
elseif c(k) == ')'
    depth = 0;
    for a = q:-1:1
        ch = c(idx(a));
        if ch == ')', depth = depth + 1;
        elseif ch == '('
            depth = depth - 1;
            if depth == 0
                gone([idx(a) k]) = true;
                [n, gone] = barRange(c, n, gone, idx(a + 1:q - 1));
                ok = true;
                return
            end
        end
    end
end
end
