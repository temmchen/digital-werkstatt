function s = toLatex(text)
%TOLATEX Text with "¬" as LaTeX math content: \overline{...}, \wedge, \vee, \oplus.
%   Names with the combining bar (Q̄) become \overline{Q} as well.
s = render(dw.logic.notTree(text));
end

function s = render(tree)
s = '';
for i = 1:numel(tree)
    x = tree{i};
    if ischar(x)
        s = [s plain(x)]; %#ok<AGROW>
    else
        s = [s '\overline{' render(x.not) '}']; %#ok<AGROW>
    end
end
end

function out = plain(t)
bar = char(773);
out = '';
i = 1;
while i <= numel(t)
    if i < numel(t) && t(i + 1) == bar
        k = i;
        run = '';
        while k < numel(t) && t(k + 1) == bar
            run(end + 1) = t(k); %#ok<AGROW>
            k = k + 2;
        end
        out = [out '\overline{' strrep(run, '_', '\_') '}']; %#ok<AGROW>
        i = k;
        continue
    end
    switch t(i)
        case '∧', r = '\wedge ';
        case '∨', r = '\vee ';
        case '⊕', r = '\oplus ';
        case '·', r = '\cdot ';
        case '_', r = '\_';
        case '→', r = '\rightarrow ';
        otherwise, r = t(i);
    end
    out = [out r]; %#ok<AGROW>
    i = i + 1;
end
end
