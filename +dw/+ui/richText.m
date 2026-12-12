function h = richText(h, lines, varargin)
%RICHTEXT Show text with NOT as a bar (Ā, bar over brackets) in a uihtml component.
%   h = dw.ui.richText(parent)                        creates the component
%   dw.ui.richText(h, lines, 'FontSize', 13, ...)     sets the text (char or cell of lines)
%   dw.ui.richText(h, struct('header', {{...}}, 'rows', {{...}}))   a table (rows: cell matrix)
%   Options: FontSize (px), Color ([r g b]), Bold, Align ('left'|'center'), Scroll.
%   Plain labels and tables cannot draw a bar over a bracket; this component can
%   (same CSS as the web version, class "ov").
if nargin < 2
    h = uihtml(h, 'HTMLSource', '<html><body></body></html>');
    return
end
opt = struct('FontSize', 13, 'Color', [0 0 0], 'Bold', false, 'Align', 'left', 'Scroll', true);
for i = 1:2:numel(varargin)
    opt.(varargin{i}) = varargin{i + 1};
end
if isstruct(lines)
    cellHtml = @(tag, x) ['<' tag '>' dw.logic.toHtml(x) '</' tag '>'];
    head = strjoin(cellfun(@(x) cellHtml('th', x), lines.header, 'UniformOutput', false), '');
    body = ['<table><tr>' head '</tr>'];
    for r = 1:size(lines.rows, 1)
        body = [body '<tr>' strjoin(cellfun(@(x) cellHtml('td', x), lines.rows(r, :), 'UniformOutput', false), '') '</tr>']; %#ok<AGROW>
    end
    body = [body '</table>'];
else
    lines = cellstr(lines);
    body = strjoin(cellfun(@(l) ['<p>' dw.logic.toHtml(l) '</p>'], lines, 'UniformOutput', false), '');
end
weight = 'normal';
if opt.Bold, weight = 'bold'; end
overflow = 'hidden';
if opt.Scroll, overflow = 'auto'; end
css = sprintf(['html,body{margin:0;padding:0;background:transparent;overflow:%s}' ...
    'body{font-family:-apple-system,"Segoe UI",Helvetica,Arial,sans-serif;font-size:%dpx;' ...
    'color:rgb(%d,%d,%d);font-weight:%s;text-align:%s;line-height:1.45}' ...
    'p{margin:0 0 .25em 0;padding-top:.15em}.ov{display:inline-block;line-height:1.05;border-top:.075em solid currentColor;white-space:nowrap}' ...
    'table{border-collapse:collapse;width:100%%}td,th{border:1px solid #ccc;padding:.2em .45em;text-align:left}' ...
    'th{background:#eee}'], overflow, round(opt.FontSize), round(255 * opt.Color), weight, opt.Align);
h.HTMLSource = ['<html><head><meta charset="utf-8"><style>' css '</style></head><body>' body '</body></html>'];
end
