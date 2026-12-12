function tree = notTree(text)
%NOTTREE Display tree of a text with "¬": cell array of char and structs with field not.
%   NOT is shown as a bar: ¬A, ¬S1 bar over the name; ¬(A ∧ B) bar over the bracket
%   content (the brackets go away); ¬¬A and ¬(¬A ∧ B) stack the bars. "¬" that is not
%   directly followed by a name, "(" or "¬" stays text. Same rules as web/js/core/notation.js.
text = char(text);
tree = {};
plain = '';
i = 1;
while i <= numel(text)
    [item, stop] = operand(text, i);
    if ~isempty(item)
        if ~isempty(plain), tree{end + 1} = plain; plain = ''; end %#ok<AGROW>
        tree{end + 1} = item; %#ok<AGROW>
        i = stop;
    else
        plain(end + 1) = text(i); %#ok<AGROW>
        i = i + 1;
    end
end
if ~isempty(plain), tree{end + 1} = plain; end
end

function [item, stop] = operand(s, i)
item = [];
stop = i;
if s(i) ~= '¬' || i == numel(s), return, end
j = i + 1;
if s(j) == '('
    depth = 0;
    for k = j:numel(s)
        if s(k) == '('
            depth = depth + 1;
        elseif s(k) == ')'
            depth = depth - 1;
            if depth == 0
                item = struct('not', {dw.logic.notTree(s(j + 1:k - 1))});
                stop = k + 1;
                return
            end
        end
    end
elseif s(j) == '¬'
    [inner, stop] = operand(s, j);
    if ~isempty(inner), item = struct('not', {{inner}}); end
else
    k = j;
    while k <= numel(s) && dw.logic.isNameChar(s(k))
        k = k + 1;
    end
    if k > j
        item = struct('not', {{s(j:k - 1)}});
        stop = k;
    end
end
end
