function geo = schematic(ax, circuit, varargin)
%SCHEMATIC Draw a circuit as a function block diagram with IEC 60617 symbols.
%   dw.draw.schematic(ax, circuit, 'Unit', pointsPerGridUnit, 'Color', [0 0 0])
%   The axes is scaled so that one grid unit has the same length in x and y.
%   Further options: 'Extent' [x1 y1 x2 y2] (fixed canvas), 'Grid' (dots),
%   'Selected' (id of an element or 'wire:<n>'), 'Armed' (pin name), 'Open' (true: mark open inputs).
%   geo.handles holds the objects that dw.draw.updateLevels changes during a simulation.
opt = struct('Unit', [], 'Color', [0 0 0], 'Accent', [142 27 107] / 255, 'LineWidth', 0.9, ...
    'Extent', [], 'Grid', false, 'Selected', '', 'Armed', '', 'Open', false);
for i = 1:2:numel(varargin)
    opt.(varargin{i}) = varargin{i + 1};
end
geo = dw.draw.layout(circuit);
if ~isempty(opt.Extent)
    geo.extent = opt.Extent;
end
ext = geo.extent;
delete(ax.Children);
ax.Visible = 'off';
ax.NextPlot = 'add';
ax.YDir = 'reverse';
ax.XLim = ext([1 3]);
ax.YLim = ext([2 4]);
ax.DataAspectRatio = [1 1 1];
if isempty(opt.Unit)
    sz = dw.ui.TimingDiagram.sizeInPoints(ax);
    opt.Unit = min(sz(1) / (ext(3) - ext(1)), sz(2) / (ext(4) - ext(2)));
end
u = opt.Unit;
col = opt.Color;
lw = opt.LineWidth;
gp = {'Parent', ax, 'HitTest', 'off', 'PickableParts', 'none'};
tp = [gp, {'Interpreter', 'none', 'Color', col, 'Clipping', 'off'}];
fsSymbol = max(6, 0.80 * u);
fsPin = max(5, 0.56 * u);
fsId = max(5, 0.50 * u);

    function circle(cx, cy, r, face)
        a = linspace(0, 2 * pi, 40);
        patch('XData', cx + r * cos(a), 'YData', cy + r * sin(a), 'FaceColor', face, ...
            'EdgeColor', col, 'LineWidth', lw, gp{:});
    end

if opt.Grid
    [gx, gy] = meshgrid(ceil(ext(1)):floor(ext(3)), ceil(ext(2)):floor(ext(4)));
    line(gx(:), gy(:), 'LineStyle', 'none', 'Marker', '.', 'MarkerSize', 3, 'Color', [0.72 0.72 0.72], gp{:});
end
selColor = [0.85 0.45 0];
handles = struct('wire', gobjects(1, numel(geo.wires)), 'level', gobjects(1, 0), 'levelSource', {{}}, ...
    'count', gobjects(1, 0), 'countBlock', {{}}, 'lamp', gobjects(1, 0), 'lampId', {{}}, ...
    'inputBox', gobjects(1, 0), 'inputId', {{}});

% wires first, elements on top
for w = 1:numel(geo.wires)
    path = geo.wires{w};
    if isempty(path)
        path = [NaN NaN];
    end
    wcol = col;
    wlw = lw;
    if strcmp(opt.Selected, sprintf('wire:%d', w))
        wcol = selColor;
        wlw = lw * 2.5;
    elseif geo.failed(w)
        wcol = [0.8 0 0];
    end
    handles.wire(w) = line(path(:, 1), path(:, 2), 'Color', wcol, 'LineWidth', wlw, 'LineJoin', 'miter', gp{:});
end
for i = 1:size(geo.dots, 1)
    circle(geo.dots(i, 1), geo.dots(i, 2), 0.11, col);
end
% one level label per driven source pin (filled in by dw.draw.updateLevels)
sourceNames = unique(cellfun(@(wr) wr.from, dw.io.asCells(geo.circuit.wires), 'UniformOutput', false), 'stable');
for i = 1:numel(sourceNames)
    if isKey(geo.pinOut, sourceNames{i})
        pos = geo.pinOut(sourceNames{i});
        handles.level(end + 1) = text(pos(1) + 0.12, pos(2) - 0.32, '', 'FontSize', fsId * 1.1, 'FontWeight', 'bold', ...
            'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle', tp{:}, 'Color', opt.Accent);
        handles.levelSource{end + 1} = sourceNames{i};
    end
end
if ~isempty(opt.Armed)
    pos = [];
    if isKey(geo.pinOut, opt.Armed)
        pos = geo.pinOut(opt.Armed);
    elseif isKey(geo.pinIn, opt.Armed)
        pos = geo.pinIn(opt.Armed);
    end
    if ~isempty(pos)
        circle(pos(1), pos(2), 0.3, selColor);
    end
end

targets = cellfun(@(wr) wr.to, dw.io.asCells(geo.circuit.wires), 'UniformOutput', false);

    function c = pick(id)
        if strcmp(opt.Selected, id)
            c = selColor;
        else
            c = col;
        end
    end

for i = 1:numel(geo.inputs)
    e = geo.inputs(i);
    x = e.x;
    y = e.y;
    patch('XData', [x, x + e.w - 0.35, x + e.w, x + e.w - 0.35, x], ...
        'YData', [y - 0.4, y - 0.4, y, y + 0.4, y + 0.4], ...
        'FaceColor', 'w', 'EdgeColor', pick(e.id), 'LineWidth', lw * (1 + 1.5 * strcmp(opt.Selected, e.id)), gp{:});
    handles.inputBox(end + 1) = ax.Children(1);
    handles.inputId{end + 1} = e.id;
    text(x + (e.w - 0.2) / 2, y, e.name, 'FontSize', fsPin * 1.1, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', tp{:});
    text(x - 0.2, y, e.id, 'FontSize', fsId, 'HorizontalAlignment', 'right', ...
        'VerticalAlignment', 'middle', tp{:}, 'Color', opt.Accent);
end

for i = 1:numel(geo.outputs)
    e = geo.outputs(i);
    x = e.x;
    y = e.y;
    patch('XData', [x, x + 0.35, x + e.w, x + e.w, x + 0.35], ...
        'YData', [y, y - 0.4, y - 0.4, y + 0.4, y + 0.4], ...
        'FaceColor', 'w', 'EdgeColor', pick(e.id), 'LineWidth', lw * (1 + 1.5 * strcmp(opt.Selected, e.id)), gp{:});
    handles.lamp(end + 1) = ax.Children(1);
    handles.lampId{end + 1} = e.id;
    text(x + 0.2 + (e.w - 0.2) / 2, y, e.name, 'FontSize', fsPin * 1.1, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', tp{:});
    text(x + e.w + 0.2, y, e.id, 'FontSize', fsId, 'HorizontalAlignment', 'left', ...
        'VerticalAlignment', 'middle', tp{:}, 'Color', opt.Accent);
end

for b = 1:numel(geo.blocks)
    e = geo.blocks(b);
    x = e.x;
    y = e.y;
    patch('XData', [x, x + e.w, x + e.w, x], 'YData', [y, y, y + e.h, y + e.h], ...
        'FaceColor', 'w', 'EdgeColor', pick(e.id), 'LineWidth', lw * (1.4 + 1.5 * strcmp(opt.Selected, e.id)), gp{:});
    text(x, y - 0.12, e.id, 'FontSize', fsId, 'HorizontalAlignment', 'left', ...
        'VerticalAlignment', 'bottom', tp{:}, 'Color', opt.Accent);
    isCounter = strcmp(e.def.category, 'counter');
    isFlipflop = strcmp(e.def.category, 'flipflop');

    for j = 1:numel(e.inPins)
        py = y + j;
        negated = e.neg(j) || (isCounter && j == 1 && strcmp(e.p.edge, 'falling'));
        if negated
            line([x - 0.5, x - 0.36], [py py], 'Color', col, 'LineWidth', lw, gp{:});
            circle(x - 0.18, py, 0.18, 'w');
        else
            line([x - 0.5, x], [py py], 'Color', col, 'LineWidth', lw, gp{:});
        end
        if opt.Open && ~any(strcmp(targets, [e.id '.' e.inPins{j}]))
            text(x - 0.62, py, '×', 'FontSize', fsPin * 1.2, 'FontWeight', 'bold', 'HorizontalAlignment', 'right', ...
                'VerticalAlignment', 'middle', tp{:}, 'Color', [0.8 0 0]);
        end
        label = '';
        offset = 0.22;
        if isFlipflop
            label = e.inPins{j};
            if (strcmp(e.p.priority, 'reset') && strcmp(label, 'R')) || ...
                    (strcmp(e.p.priority, 'set') && strcmp(label, 'S'))
                label = [label '1']; %#ok<AGROW>   % IEC: "1" marks the dominant input
            end
        elseif isCounter
            if j == 1
                line([x, x + 0.4, x], [py - 0.25, py, py + 0.25], 'Color', col, 'LineWidth', lw, gp{:});
                offset = 0.55;
                if e.def.direction > 0
                    label = '+';
                else
                    label = '−';
                end
            else
                label = e.inPins{j};
            end
        end
        if ~isempty(label)
            text(x + offset, py, label, 'FontSize', fsPin, 'HorizontalAlignment', 'left', ...
                'VerticalAlignment', 'middle', tp{:});
        end
    end

    for j = 1:numel(e.outPins)
        py = y + j;
        name = e.outPins{j};
        negated = strcmp(e.type, 'not') || strcmp(name, 'NQ');
        if negated
            circle(x + e.w + 0.18, py, 0.18, 'w');
            line([x + e.w + 0.36, x + e.w + 0.5], [py py], 'Color', col, 'LineWidth', lw, gp{:});
        else
            line([x + e.w, x + e.w + 0.5], [py py], 'Color', col, 'LineWidth', lw, gp{:});
        end
        label = '';
        if isFlipflop
            label = 'Q';
        elseif isCounter
            if strcmp(name, 'GE')
                label = sprintf('≥%d', e.p.threshold);
            else
                label = name;
            end
        end
        if ~isempty(label)
            text(x + e.w - 0.22, py, label, 'FontSize', fsPin, 'HorizontalAlignment', 'right', ...
                'VerticalAlignment', 'middle', tp{:});
        end
    end

    if isCounter
        if e.p.modulo == 2 ^ e.p.bits
            header = sprintf('CTR%d', e.p.bits);
        else
            header = sprintf('CTR DIV %d', e.p.modulo);
        end
        text(x + e.w / 2, y + 0.42, header, 'FontSize', fsPin, 'FontWeight', 'bold', ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', tp{:});
        handles.count(end + 1) = text(x + e.w / 2, y + e.h - 0.45, '', 'FontSize', fsSymbol, 'FontWeight', 'bold', ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', tp{:}, 'Color', opt.Accent);
        handles.countBlock{end + 1} = e.id;
    elseif ~isFlipflop
        text(x + e.w / 2, y + e.h / 2, e.def.symbol, 'FontSize', fsSymbol, 'FontWeight', 'bold', ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', tp{:});
    end
end

% probes: small flag at the source pin
probes = dw.io.asCells(geo.circuit.probes);
for i = 1:numel(probes)
    if isKey(geo.pinOut, probes{i}.source)
        pos = geo.pinOut(probes{i}.source);
        line(pos(1) + [0 0.25], pos(2) + [0 0.55], 'Color', pick(probes{i}.id), 'LineWidth', lw, gp{:});
        text(pos(1) + 0.3, pos(2) + 0.62, ['◆ ' probes{i}.name], 'FontSize', fsId, 'HorizontalAlignment', 'left', ...
            'VerticalAlignment', 'middle', tp{:}, 'Color', pick(probes{i}.id));
    end
end
geo.handles = handles;
geo.style = struct('Color', col, 'Accent', opt.Accent, 'LineWidth', lw);
dw.ui.barTexts(ax);      % NOT as a bar over the name
end
