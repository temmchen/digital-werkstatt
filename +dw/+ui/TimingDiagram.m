classdef TimingDiagram < handle
    %TIMINGDIAGRAM Timing diagram (Zeitablaufdiagramm / chronogramme) on one axes.
    %   d = dw.ui.TimingDiagram(ax)            ax: axes or uiaxes
    %   d.setData(result)                      result of dw.sim.simulate (or traces, nSteps)
    %   d.setView(k0, k1)  d.showAll()         visible step range
    %   d.setCursor(k)                         measurement cursor (NaN = off)
    %
    %   All graphics objects are created once per trace layout; afterwards
    %   only their data change. The axes uses typographic points as data
    %   units, so the component looks the same on screen and in a PDF.
    %   Nothing depends on dragging: clicks are reported via ClickedFcn(k, traceIndex).

    properties (SetAccess = private)
        Axes
        Traces = struct('id', {}, 'name', {}, 'label', {}, 'group', {}, 'kind', {}, ...
            'values', {}, 'hatch', {}, 'arrow', {}, 'bits', {})
        Steps = 0
        View = [0 16]
        Cursor = NaN
        Geometry = struct()
    end

    properties
        Style
        LevelNames = '01'       % '01' or 'LH'
        LabelMode = 'both'      % 'both' ("I1 · Start") or 'name'
        BusFormat = 'dec'       % 'dec' | 'bin' | 'hex'
        ShowArrows = true
        ShowValue = true        % current level (or level at the cursor) at the right edge
        Blank = {}              % ids of traces drawn as an empty grid (worksheet)
        Wrong = struct()        % id -> logical row: steps marked as wrong (hatched)
        Guides = {}             % ids of traces that get a dotted line at the high level (to draw on)
        StepLabel = 'k'
        ClickedFcn = []
    end

    properties (Access = private)
        H = struct()
        LayoutKey = ''
    end

    methods
        function obj = TimingDiagram(ax, varargin)
            obj.Axes = ax;
            obj.Style = dw.ui.TimingDiagram.style('screen');
            for i = 1:2:numel(varargin)
                obj.(varargin{i}) = varargin{i + 1};
            end
            ax.Visible = 'off';
            ax.NextPlot = 'add';
            ax.XLimMode = 'manual';
            ax.YLimMode = 'manual';
            ax.PickableParts = 'all';
            ax.ButtonDownFcn = @(~, ~) obj.onClick();
            try
                ax.Toolbar.Visible = 'off';
                disableDefaultInteractivity(ax);
            catch
                % toolbar and default interactions do not exist for every axes type
            end
        end

        function setData(obj, traces, nSteps)
            if isfield(traces, 'traces')
                nSteps = traces.steps;
                traces = traces.traces;
            end
            obj.Traces = traces;
            obj.Steps = nSteps;
            obj.refresh();
        end

        function setState(obj, traces, nSteps, view, cursor)
            %SETSTATE Data, visible range and cursor in one call (one redraw; used by the live simulation).
            obj.Traces = traces;
            obj.Steps = nSteps;
            obj.View = [max(0, round(view(1))), max(round(view(1)) + 1, round(view(2)))];
            obj.Cursor = cursor;
            key = sprintf('%d%s|', numel(obj.Traces), strjoin({obj.Traces.kind}, ','));
            key = [key strjoin({obj.Traces.group}, ',')];
            if ~strcmp(key, obj.LayoutKey) || ~isfield(obj.H, 'frame') || ~isvalid(obj.H.frame)
                obj.refresh();
            else
                obj.update();
            end
        end

        function setView(obj, k0, k1)
            k0 = max(0, round(k0));
            k1 = max(k0 + 1, round(k1));
            obj.View = [k0 k1];
            obj.update();
        end

        function showAll(obj)
            obj.setView(0, max(obj.Steps, 1));
        end

        function setCursor(obj, k)
            obj.Cursor = k;
            obj.update();
        end

        function refresh(obj)
            %REFRESH Recompute the layout (after data, style or size changes) and redraw.
            key = sprintf('%d%s|', numel(obj.Traces), strjoin({obj.Traces.kind}, ','));
            key = [key strjoin({obj.Traces.group}, ',')];
            if ~strcmp(key, obj.LayoutKey) || ~isfield(obj.H, 'frame') || ~isvalid(obj.H.frame)
                obj.build();
                obj.LayoutKey = key;
            end
            obj.layout();
            obj.update();
        end

        function update(obj)
            %UPDATE Push the data of the visible range into the existing graphics objects.
            if ~isfield(obj.H, 'frame') || ~isvalid(obj.H.frame)
                return
            end
            g = obj.Geometry;
            s = obj.Style;
            k0 = obj.View(1);
            k1 = obj.View(2);
            pps = (g.right - g.left) / (k1 - k0);
            g.pps = pps;
            xOf = @(k) g.left + (k - k0) * pps;
            nT = numel(obj.Traces);
            ks = k0:min(k1, obj.Steps) - 1;
            valueStep = obj.Steps - 1;
            if ~isnan(obj.Cursor)
                valueStep = obj.Cursor;
            end

            % grid and step numbers
            every = dw.ui.TimingDiagram.niceStep(4 / pps);
            gk = k0:k1;
            gk = gk(mod(gk, every) == 0);
            gx = [];
            gy = [];
            for t = 1:nT
                % no grid behind the numbers of a bus trace
                if strcmp(obj.Traces(t).kind, 'bus') && ~any(strcmp(obj.Traces(t).id, obj.Blank))
                    continue
                end
                [sx, sy] = dw.ui.TimingDiagram.segments(xOf(gk), xOf(gk), ...
                    repmat(g.rowBottom(t), size(gk)), repmat(g.rowBottom(t) + g.rowHeight, size(gk)));
                gx = [gx, sx]; %#ok<AGROW>
                gy = [gy, sy]; %#ok<AGROW>
            end
            if isempty(gx)
                gx = NaN;
                gy = NaN;
            end
            set(obj.H.grid, 'XData', gx, 'YData', gy);
            digits = numel(sprintf('%d', max(k1 - 1, 0)));
            numEvery = dw.ui.TimingDiagram.niceStep((digits * 0.6 + 0.7) * s.fontSize * 0.85 / pps);
            nk = k0:k1 - 1;
            nk = nk(mod(nk, numEvery) == 0);
            for i = 1:numel(obj.H.stepNum)
                if i <= numel(nk)
                    set(obj.H.stepNum(i), 'Position', [xOf(nk(i)) + pps / 2, g.plotBottom - 3, 0], ...
                        'String', sprintf('%d', nk(i)), 'Visible', 'on');
                else
                    obj.H.stepNum(i).Visible = 'off';
                end
            end

            hx = [];
            hy = [];
            ax_ = [];
            ay_ = [];
            busText = 0;
            for t = 1:nT
                tr = obj.Traces(t);
                lo = g.low(t);
                hi = g.high(t);
                blank = any(strcmp(tr.id, obj.Blank));
                v = tr.values(ks + 1);
                if blank
                    v = nan(size(v));
                end
                if strcmp(tr.kind, 'bit')
                    x = reshape([xOf(ks); xOf(ks + 1)], 1, []);
                    y = reshape([v; v], 1, []);
                    % a drawn cell next to an empty one still gets its own horizontal stroke
                    set(obj.H.trace(t), 'XData', x, 'YData', lo + y * (hi - lo));
                    if obj.ShowArrows && ~isempty(tr.arrow) && ~blank && numel(ks) > 1
                        rising = strcmp(tr.arrow, 'rising');
                        d = diff(v);
                        ek = ks(find(d == (2 * rising - 1)) + 1);
                        a = min(0.27 * s.fontSize, pps * 0.24);
                        b = min(0.36 * s.fontSize, (hi - lo) * 0.28) * (2 * rising - 1);
                        mid = (lo + hi) / 2;
                        for e = ek
                            ax_ = [ax_, xOf(e) - a, xOf(e), xOf(e) + a, NaN]; %#ok<AGROW>
                            ay_ = [ay_, mid - b, mid + b, mid - b, NaN]; %#ok<AGROW>
                        end
                    end
                    obj.H.value(t).String = obj.levelText(tr, valueStep, blank || ~obj.ShowValue);
                else
                    [x, y, runs] = obj.busPath(v, ks, xOf, lo, hi, pps, blank);
                    set(obj.H.trace(t), 'XData', x, 'YData', y);
                    for r = 1:size(runs, 1)
                        if isnan(runs(r, 3))
                            continue
                        end
                        label = obj.busText(runs(r, 3), tr.bits);
                        width = (runs(r, 2) - runs(r, 1)) * pps;
                        if width >= numel(label) * s.fontSize * 0.62 + 2 && busText < numel(obj.H.busText)
                            busText = busText + 1;
                            set(obj.H.busText(busText), 'String', label, 'Visible', 'on', ...
                                'Position', [xOf((runs(r, 1) + runs(r, 2)) / 2), (lo + hi) / 2, 0]);
                        end
                    end
                    if blank || ~obj.ShowValue || valueStep < 0 || valueStep >= obj.Steps || isnan(tr.values(valueStep + 1))
                        obj.H.value(t).String = '';
                    else
                        obj.H.value(t).String = obj.busText(tr.values(valueStep + 1), tr.bits);
                    end
                end
                marks = tr.hatch(ks + 1);
                if isfield(obj.Wrong, tr.id)
                    wrongRow = obj.Wrong.(tr.id);
                    wrongRow(end + 1:obj.Steps) = false;
                    marks = marks | wrongRow(ks + 1);
                end
                if ~blank && any(marks)
                    for k = ks(marks)
                        for i = 0:2
                            hx = [hx, xOf(k) + i * pps / 3, xOf(k) + (i + 1) * pps / 3, NaN]; %#ok<AGROW>
                            hy = [hy, lo, hi, NaN]; %#ok<AGROW>
                        end
                    end
                end
            end
            for i = busText + 1:numel(obj.H.busText)
                obj.H.busText(i).Visible = 'off';
            end
            set(obj.H.hatch, 'XData', hx, 'YData', hy);
            set(obj.H.arrows, 'XData', ax_, 'YData', ay_);

            if isnan(obj.Cursor) || obj.Cursor < k0 || obj.Cursor >= k1
                obj.H.cursor.Visible = 'off';
            else
                cx = xOf(obj.Cursor);
                set(obj.H.cursor, 'XData', [cx, cx + pps, cx + pps, cx], ...
                    'YData', [g.plotBottom, g.plotBottom, g.plotTop, g.plotTop], 'Visible', 'on');
            end
            obj.Geometry = g;
            drawnow limitrate
        end

        function [k, traceIndex, upper] = hitTest(obj, point)
            %HITTEST Step number and trace index under a point (axes coordinates, in points).
            %   upper: true if the point is in the upper half of the trace row.
            g = obj.Geometry;
            k = NaN;
            traceIndex = 0;
            upper = false;
            if isempty(fieldnames(g)) || point(1) < g.left || point(1) > g.right
                return
            end
            k = obj.View(1) + floor((point(1) - g.left) / g.pps);
            for t = 1:numel(obj.Traces)
                if point(2) >= g.rowBottom(t) && point(2) < g.rowBottom(t) + g.rowHeight
                    traceIndex = t;
                    upper = point(2) >= (g.low(t) + g.high(t)) / 2;
                end
            end
        end
    end

    methods (Access = private)
        function build(obj)
            ax = obj.Axes;
            delete(ax.Children);
            s = obj.Style;
            nT = numel(obj.Traces);
            np = {'Parent', ax, 'HitTest', 'off', 'PickableParts', 'none'};
            tp = [np, {'Interpreter', 'none', 'FontSize', s.fontSize, 'Clipping', 'off'}];
            h = struct();
            h.cursor = patch('XData', nan(1, 4), 'YData', nan(1, 4), 'FaceColor', s.accent, ...
                'FaceAlpha', 0.14, 'EdgeColor', s.accent, 'LineWidth', 1, 'Visible', 'off', np{:});
            h.grid = line(NaN, NaN, 'Color', s.gridColor, 'LineStyle', '--', 'LineWidth', s.gridWidth, np{:});
            h.base = line(NaN, NaN, 'Color', s.gridColor, 'LineStyle', '-', 'LineWidth', s.gridWidth, np{:});
            h.guide = line(NaN, NaN, 'Color', s.gridColor, 'LineStyle', ':', 'LineWidth', s.gridWidth * 1.5, np{:});
            h.sep = line(NaN, NaN, 'Color', s.frameColor, 'LineStyle', '-', 'LineWidth', s.frameWidth, np{:});
            h.frame = line(NaN, NaN, 'Color', s.frameColor, 'LineStyle', '-', 'LineWidth', s.frameWidth, np{:});
            h.hatch = line(NaN, NaN, 'Color', s.hatchColor, 'LineStyle', '-', 'LineWidth', s.gridWidth * 1.6, np{:});
            h.groupBar = gobjects(1, 3);
            for i = 1:3
                h.groupBar(i) = line(NaN, NaN, 'LineWidth', 3, np{:});
            end
            h.trace = gobjects(1, nT);
            h.name = gobjects(1, nT);
            h.lvl0 = gobjects(1, nT);
            h.lvl1 = gobjects(1, nT);
            h.value = gobjects(1, nT);
            for t = 1:nT
                color = s.color.(obj.Traces(t).group);
                width = s.traceWidth;
                if strcmp(obj.Traces(t).kind, 'bus')
                    width = s.traceWidth * 0.7;
                end
                h.trace(t) = line(NaN, NaN, 'Color', color, 'LineWidth', width, ...
                    'LineJoin', 'miter', np{:});
                h.name(t) = text(0, 0, '', 'Color', color, 'HorizontalAlignment', 'left', ...
                    'VerticalAlignment', 'middle', 'FontWeight', 'bold', tp{:});
                h.lvl0(t) = text(0, 0, '', 'Color', s.textColor, 'HorizontalAlignment', 'right', ...
                    'VerticalAlignment', 'middle', tp{:}, 'FontSize', s.fontSize * 0.8);
                h.lvl1(t) = text(0, 0, '', 'Color', s.textColor, 'HorizontalAlignment', 'right', ...
                    'VerticalAlignment', 'middle', tp{:}, 'FontSize', s.fontSize * 0.8);
                h.value(t) = text(0, 0, '', 'Color', color, 'HorizontalAlignment', 'left', ...
                    'VerticalAlignment', 'middle', 'FontWeight', 'bold', tp{:});
            end
            h.arrows = line(NaN, NaN, 'Color', s.color.input, 'LineWidth', s.traceWidth * 0.75, np{:});
            h.stepNum = gobjects(1, 70);
            for i = 1:numel(h.stepNum)
                h.stepNum(i) = text(0, 0, '', 'Color', s.textColor, 'HorizontalAlignment', 'center', ...
                    'VerticalAlignment', 'top', 'Visible', 'off', tp{:}, 'FontSize', s.fontSize * 0.85);
            end
            h.busText = gobjects(1, 80);
            for i = 1:numel(h.busText)
                h.busText(i) = text(0, 0, '', 'Color', s.textColor, 'HorizontalAlignment', 'center', ...
                    'VerticalAlignment', 'middle', 'Visible', 'off', tp{:}, 'FontSize', s.fontSize * 0.9);
            end
            h.stepLabel = text(0, 0, '', 'Color', s.textColor, 'HorizontalAlignment', 'right', ...
                'VerticalAlignment', 'top', 'FontAngle', 'italic', tp{:}, 'FontSize', s.fontSize * 0.85);
            obj.H = h;
        end

        function layout(obj)
            ax = obj.Axes;
            s = obj.Style;
            sz = dw.ui.TimingDiagram.sizeInPoints(ax);
            W = max(sz(1), 50);
            Ht = max(sz(2), 30);
            ax.XLim = [0 W];
            ax.YLim = [0 Ht];
            nT = numel(obj.Traces);
            labels = obj.labels();
            nameChars = max([cellfun(@numel, labels), 2]);
            busChars = 1;
            for t = 1:nT
                if strcmp(obj.Traces(t).kind, 'bus')
                    busChars = max(busChars, numel(obj.busText(2 ^ obj.Traces(t).bits - 1, obj.Traces(t).bits)));
                end
            end
            g = struct();
            g.left = 9 + nameChars * s.fontSize * 0.60 + s.fontSize * 1.5;
            if obj.ShowValue
                g.right = W - (busChars * s.fontSize * 0.62 + 8);
            else
                g.right = W - 1;
            end
            bottomH = s.fontSize * 1.7;
            topPad = 3;
            groups = {obj.Traces.group};
            nGaps = max(0, numel(unique(groups)) - 1);
            gap = s.groupGap;
            rowH = min(s.rowHeight, (Ht - bottomH - topPad - nGaps * gap) / max(nT, 1));
            g.rowHeight = rowH;
            g.plotTop = Ht - topPad;
            y = g.plotTop;
            g.rowBottom = zeros(1, nT);
            sepY = [];
            barY = nan(3, 2);
            order = {'input', 'probe', 'output'};
            for t = 1:nT
                if t > 1 && ~strcmp(groups{t}, groups{t - 1})
                    y = y - gap;
                    sepY(end + 1) = y + gap / 2; %#ok<AGROW>
                end
                y = y - rowH;
                g.rowBottom(t) = y;
                gi = find(strcmp(order, groups{t}));
                barY(gi, 1) = min([barY(gi, 1), y + 2]);
                barY(gi, 2) = max([barY(gi, 2), y + rowH - 2]);
            end
            g.plotBottom = y;
            g.low = g.rowBottom + 0.20 * rowH;
            g.high = g.rowBottom + 0.78 * rowH;
            g.pps = (g.right - g.left) / (obj.View(2) - obj.View(1));
            obj.Geometry = g;

            h = obj.H;
            set(h.frame, 'XData', [g.left g.right g.right g.left g.left], ...
                'YData', [g.plotBottom g.plotBottom g.plotTop g.plotTop g.plotBottom]);
            [sx, sy] = dw.ui.TimingDiagram.segments(zeros(size(sepY)), repmat(W, size(sepY)), sepY, sepY);
            set(h.sep, 'XData', sx, 'YData', sy);
            [bx, by] = dw.ui.TimingDiagram.segments(repmat(g.left, 1, nT), repmat(g.right, 1, nT), g.low, g.low);
            set(h.base, 'XData', bx, 'YData', by);
            isBlank = ismember({obj.Traces.id}, [obj.Blank, obj.Guides]) & strcmp({obj.Traces.kind}, 'bit');
            [ux, uy] = dw.ui.TimingDiagram.segments(repmat(g.left, 1, nnz(isBlank)), ...
                repmat(g.right, 1, nnz(isBlank)), g.high(isBlank), g.high(isBlank));
            set(h.guide, 'XData', ux, 'YData', uy);
            for i = 1:3
                if isnan(barY(i, 1))
                    set(h.groupBar(i), 'XData', NaN, 'YData', NaN);
                else
                    set(h.groupBar(i), 'XData', [2.5 2.5], 'YData', barY(i, :), 'Color', s.color.(order{i}));
                end
            end
            for t = 1:nT
                mid = (g.low(t) + g.high(t)) / 2;
                set(h.name(t), 'Position', [8, mid, 0], 'String', dw.logic.toUnicode(labels{t}));
                set(h.value(t), 'Position', [g.right + 5, mid, 0]);
                if strcmp(obj.Traces(t).kind, 'bit')
                    set(h.lvl0(t), 'Position', [g.left - 3, g.low(t), 0], 'String', obj.LevelNames(1));
                    set(h.lvl1(t), 'Position', [g.left - 3, g.high(t), 0], 'String', obj.LevelNames(2));
                else
                    set(h.lvl0(t), 'String', '');
                    set(h.lvl1(t), 'String', '');
                end
            end
            set(h.stepLabel, 'Position', [g.left - 3, g.plotBottom - 3, 0], 'String', obj.StepLabel);
        end

        function labels = labels(obj)
            if strcmp(obj.LabelMode, 'name')
                labels = {obj.Traces.name};
                for t = 1:numel(labels)
                    if strcmp(obj.Traces(t).kind, 'bus')
                        labels{t} = obj.Traces(t).label;
                    end
                end
            else
                labels = {obj.Traces.label};
            end
        end

        function str = levelText(obj, tr, k, blank)
            if blank || k < 0 || k >= obj.Steps || isnan(tr.values(k + 1))
                str = '';
            else
                str = obj.LevelNames(tr.values(k + 1) + 1);
            end
        end

        function str = busText(obj, value, bits)
            switch obj.BusFormat
                case 'bin'
                    str = dec2bin(value, bits);
                case 'hex'
                    str = dec2hex(value, ceil(bits / 4));
                otherwise
                    str = sprintf('%d', value);
            end
        end

        function [x, y, runs] = busPath(~, v, ks, xOf, lo, hi, pps, blank)
            %BUSPATH Outline of a bus trace: two rails with a crossing at every change of value.
            x = [];
            y = [];
            runs = zeros(0, 3);
            if isempty(ks)
                return
            end
            if blank
                x = [xOf(ks(1)), xOf(ks(end) + 1), NaN, xOf(ks(1)), xOf(ks(end) + 1)];
                y = [hi, hi, NaN, lo, lo];
                return
            end
            change = [true, ~(diff(v) == 0)];      % NaN (empty) cells are runs of their own
            starts = ks(change);
            ends = [starts(2:end), ks(end) + 1];
            d = min(0.18 * pps, 3);
            top = [];
            bot = [];
            for r = 1:numel(starts)
                a = xOf(starts(r));
                b = xOf(ends(r));
                first = r == 1;
                last = r == numel(starts);
                xa = a + d * ~first;
                xb = b - d * ~last;
                top = [top; xa, hi; xb, hi]; %#ok<AGROW>
                bot = [bot; xa, lo; xb, lo]; %#ok<AGROW>
                runs(end + 1, :) = [starts(r), ends(r), v(find(ks == starts(r), 1))]; %#ok<AGROW>
            end
            % rails swap sides at each change, which draws the crossing
            x = [];
            y = [];
            for r = 1:numel(starts)
                i = 2 * r - 1;
                if mod(r, 2) == 1
                    pa = top(i:i + 1, :);
                    pb = bot(i:i + 1, :);
                else
                    pa = bot(i:i + 1, :);
                    pb = top(i:i + 1, :);
                end
                if r == 1
                    railA = pa;
                    railB = pb;
                else
                    railA = [railA; pa]; %#ok<AGROW>
                    railB = [railB; pb]; %#ok<AGROW>
                end
            end
            x = [railA(:, 1).', NaN, railB(:, 1).'];
            y = [railA(:, 2).', NaN, railB(:, 2).'];
        end

        function onClick(obj)
            point = obj.Axes.CurrentPoint(1, 1:2);
            [k, traceIndex, upper] = obj.hitTest(point);
            if isnan(k)
                return
            end
            if isempty(obj.ClickedFcn)
                if k < obj.Steps
                    obj.setCursor(k);
                end
            else
                obj.ClickedFcn(k, traceIndex, upper);
            end
        end
    end

    methods (Static)
        function s = style(name, accent)
            %STYLE Predefined styles: 'screen', 'beamer' (large) and 'print' (black and white, A4).
            if nargin < 2
                accent = [142 27 107] / 255;
            end
            s = struct();
            s.accent = accent;
            s.textColor = [0.15 0.15 0.15];
            s.frameColor = [0.35 0.35 0.35];
            s.gridColor = [0.62 0.62 0.62];
            s.hatchColor = [0.75 0.1 0.1];
            s.color = struct('input', [0.08 0.32 0.62], 'probe', [0.22 0.22 0.22], 'output', accent);
            s.fontSize = 11;
            s.traceWidth = 2.0;
            s.gridWidth = 0.5;
            s.frameWidth = 0.75;
            s.rowHeight = 36;
            s.groupGap = 8;
            switch name
                case 'beamer'
                    s.fontSize = 16;
                    s.traceWidth = 3.0;
                    s.gridWidth = 0.8;
                    s.rowHeight = 52;
                case 'print'
                    s.fontSize = 8;
                    s.traceWidth = 1.2;
                    s.gridWidth = 0.3;
                    s.frameWidth = 0.5;
                    s.rowHeight = 21;
                    s.groupGap = 5;
                    s.textColor = [0 0 0];
                    s.frameColor = [0 0 0];
                    s.gridColor = [0.45 0.45 0.45];
                    s.hatchColor = [0 0 0];
                    s.color = struct('input', [0 0 0], 'probe', [0 0 0], 'output', [0 0 0]);
            end
        end

        function h = preferredHeight(traces, style)
            %PREFERREDHEIGHT Height in points that shows all traces at the style's row height.
            nGaps = max(0, numel(unique({traces.group})) - 1);
            h = numel(traces) * style.rowHeight + nGaps * style.groupGap + style.fontSize * 1.7 + 3;
        end

        function sz = sizeInPoints(ax)
            if isa(ax, 'matlab.ui.control.UIAxes')
                p = ax.InnerPosition;
                sz = p(3:4) * 0.75;
            else
                old = ax.Units;
                ax.Units = 'points';
                p = ax.Position;
                ax.Units = old;
                sz = p(3:4);
            end
        end

        function n = niceStep(minimum)
            candidates = [1 2 5 10 20 50 100 200 500 1000];
            n = candidates(find(candidates >= minimum, 1));
            if isempty(n)
                n = candidates(end);
            end
        end

        function [x, y] = segments(x1, x2, y1, y2)
            n = numel(x1);
            x = reshape([x1(:).'; x2(:).'; nan(1, n)], 1, []);
            y = reshape([y1(:).'; y2(:).'; nan(1, n)], 1, []);
            if isempty(x)
                x = NaN;
                y = NaN;
            end
        end
    end
end
