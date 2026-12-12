function [plain, spans] = barSpans(text)
%BARSPANS Text without "¬" and the places of the bars, for drawing them as lines.
%   plain  the text as shown (¬A -> A, ¬(A ∧ B) -> A ∧ B)
%   spans  n-by-3: first and last character in plain, level (1 = lowest bar;
%          the outer bar of a stack has the higher level)
spans = zeros(0, 3);
plain = '';
walk(dw.logic.notTree(text));

    function h = walk(tree)
        % returns the number of stacked bars in this list
        h = 0;
        for i = 1:numel(tree)
            x = tree{i};
            if ischar(x)
                plain = [plain x]; %#ok<AGROW>
            else
                first = numel(plain) + 1;
                inner = walk(x.not);
                spans(end + 1, :) = [first, numel(plain), inner + 1]; %#ok<AGROW>
                h = max(h, inner + 1);
            end
        end
    end
end
