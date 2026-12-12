function file = diagram(result, file, varargin)
%DIAGRAM Timing diagram alone as PDF (vector), PNG, CSV (raw data) or TikZ, chosen by the file extension.
%   dw.export.diagram(result, 'diagram.pdf', 'LevelNames', 'LH', 'LabelMode', 'name')
opt = struct('LevelNames', '01', 'LabelMode', 'both', 'BusFormat', 'dec', 'Language', dw.config().defaultLanguage);
for i = 1:2:numel(varargin)
    opt.(varargin{i}) = varargin{i + 1};
end
[~, ~, ext] = fileparts(file);
traces = result.traces;
switch lower(ext)
    case '.csv'
        labels = labelsOf(traces, opt.LabelMode);
        lines = cell(1, result.steps + 1);
        lines{1} = strjoin([{'k'}, labels], ';');
        for k = 1:result.steps
            values = arrayfun(@(t) sprintf('%d', t.values(k)), traces, 'UniformOutput', false);
            lines{k + 1} = strjoin([{sprintf('%d', k - 1)}, values], ';');
        end
        writeText(file, strjoin(lines, newline));
    case '.tex'
        writeText(file, tikz(traces, result.steps, opt));
    otherwise
        isPdf = strcmpi(ext, '.pdf');
        if isPdf
            style = dw.ui.TimingDiagram.style('print');
        else
            style = dw.ui.TimingDiagram.style('screen', dw.config().accent);
        end
        height = dw.ui.TimingDiagram.preferredHeight(traces, style);
        width = min(1400, max(420, 110 + result.steps * style.fontSize * 1.9));
        fig = figure('Visible', 'off', 'Units', 'points', 'Position', [0 0 width height], 'Color', 'w', ...
            'MenuBar', 'none', 'ToolBar', 'none');
        cleanup = onCleanup(@() delete(fig));
        if ~isMATLABReleaseOlderThan('R2025a')
            theme(fig, 'light');
        end
        ax = axes(fig, 'Units', 'normalized', 'Position', [0 0 1 1]);
        d = dw.ui.TimingDiagram(ax, 'Style', style, 'LevelNames', opt.LevelNames, 'LabelMode', opt.LabelMode, ...
            'BusFormat', opt.BusFormat, 'ShowValue', false, 'StepLabel', dw.i18n.Translator(opt.Language).t('diagram.step'));
        d.setData(result);
        d.showAll();
        if isPdf
            exportgraphics(fig, file, 'ContentType', 'vector');
        else
            exportgraphics(fig, file, 'Resolution', 200);
        end
end
end

function labels = labelsOf(traces, mode)
if strcmp(mode, 'name')
    labels = {traces.name};
else
    labels = {traces.label};
end
end

function writeText(file, text)
fid = fopen(file, 'w', 'n', 'UTF-8');
if fid < 0
    error('dw:export:cannotWrite', 'Cannot write "%s".', file);
end
cleanup = onCleanup(@() fclose(fid));
fwrite(fid, unicode2native(text, 'UTF-8'), 'uint8');
end

function text = tikz(traces, nSteps, opt)
%TIKZ LaTeX code for the package tikz-timing (one row per trace).
labels = labelsOf(traces, opt.LabelMode);
lines = {'% \usepackage{tikz-timing}', '\begin{tikztimingtable}[timing/slope=0, timing/wscale=1.6]'};
for t = 1:numel(traces)
    v = traces(t).values;
    change = [true, ~(diff(v) == 0)];
    starts = find(change);
    lengths = diff([starts, nSteps + 1]);
    parts = cell(1, numel(starts));
    for r = 1:numel(starts)
        value = v(starts(r));
        if strcmp(traces(t).kind, 'bus')
            parts{r} = sprintf('%dD{%d}', lengths(r), value);
        elseif value
            parts{r} = sprintf('%dH', lengths(r));
        else
            parts{r} = sprintf('%dL', lengths(r));
        end
    end
    label = labels{t};
    if any(label == '¬') || any(label == char(773))
        label = ['$' dw.logic.toLatex(label) '$'];      % NOT as \overline
    else
        label = strrep(strrep(label, '·', '$\cdot$'), '_', '\_');
    end
    lines{end + 1} = sprintf('  %s & %s \\\\', label, strjoin(parts, ' ')); %#ok<AGROW>
end
lines{end + 1} = '\extracode';
lines{end + 1} = sprintf('  \\begin{pgfonlayer}{background}\\vertlines[help lines, dashed]{0,1,...,%d}\\end{pgfonlayer}', nSteps);
lines{end + 1} = '\end{tikztimingtable}';
text = strjoin(lines, newline);
end
