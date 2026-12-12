function geo = schematic(ax, circuit, varargin)
%SCHEMATIC Draw a circuit as a function block diagram with IEC 60617 symbols.
%   dw.draw.schematic(ax, circuit, 'Unit', pointsPerGridUnit, 'Color', [0 0 0])
%   The axes is scaled so that one grid unit has the same length in x and y.
opt = struct('Unit', [], 'Color', [0 0 0], 'Accent', [142 27 107] / 255, 'LineWidth', 0.9);
for i = 1:2:numel(varargin)
    opt.(varargin{i}) = varargin{i + 1};
end
geo = dw.draw.layout(circuit);
ext = geo.extent;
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

% wires first, elements on top
for w = 1:numel(geo.wires)
    path = geo.wires{w};
    if ~isempty(path)
        line(path(:, 1), path(:, 2), 'Color', col, 'LineWidth', lw, 'LineJoin', 'miter', gp{:});
    end
end
for i = 1:size(geo.dots, 1)
    circle(geo.dots(i, 1), geo.dots(i, 2), 0.11, col);
end

for i = 1:numel(geo.inputs)
    e = geo.inputs(i);
    x = e.x;
    y = e.y;
    patch('XData', [x, x + e.w - 0.35, x + e.w, x + e.w - 0.35, x], ...
        'YData', [y - 0.4, y - 0.4, y, y + 0.4, y + 0.4], ...
        'FaceColor', 'w', 'EdgeColor', col, 'LineWidth', lw, gp{:});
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
        'FaceColor', 'w', 'EdgeColor', col, 'LineWidth', lw, gp{:});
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
        'FaceColor', 'w', 'EdgeColor', col, 'LineWidth', lw * 1.4, gp{:});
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
    elseif ~isFlipflop
        text(x + e.w / 2, y + e.h / 2, e.def.symbol, 'FontSize', fsSymbol, 'FontWeight', 'bold', ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', tp{:});
    end
end
end
