function s = toUnicode(text)
%TOUNICODE Plain text with the combining bar over names (¬Q -> Q̄). A bar over a
%   bracket cannot be drawn in plain text: there "¬(…)" stays.
s = render(dw.logic.notTree(text));
end

function s = render(tree)
s = '';
for i = 1:numel(tree)
    x = tree{i};
    if ischar(x)
        s = [s x]; %#ok<AGROW>
        continue
    end
    inner = render(x.not);
    if all(arrayfun(@dw.logic.isNameChar, inner))
        s = [s dw.logic.barName(inner)]; %#ok<AGROW>
    else
        s = [s '¬(' inner ')']; %#ok<AGROW>
    end
end
end
