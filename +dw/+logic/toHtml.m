function html = toHtml(text)
%TOHTML Text with "¬" as HTML; the bar is <span class="ov"> (CSS in dw.ui.richText).
html = render(dw.logic.notTree(text));
end

function s = render(tree)
s = '';
for i = 1:numel(tree)
    x = tree{i};
    if ischar(x)
        s = [s escape(x)]; %#ok<AGROW>
    else
        s = [s sprintf('<span class="ov" style="padding-top:%.2fem">', 0.02 + 0.10 * (height(x.not) > 0)) ...
            render(x.not) '</span>']; %#ok<AGROW>
    end
end
end

function h = height(tree)
h = 0;
for i = 1:numel(tree)
    if ~ischar(tree{i}), h = max(h, 1 + height(tree{i}.not)); end
end
end

function s = escape(s)
s = strrep(s, '&', '&amp;');
s = strrep(s, '<', '&lt;');
s = strrep(s, '>', '&gt;');
s = strrep(s, '"', '&quot;');
end
