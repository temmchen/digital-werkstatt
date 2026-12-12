classdef Document < handle
    %DOCUMENT A4 PDF built from invisible classic figures.
    %   Each page is one figure with a page axes in millimetres (origin top
    %   left). Content is placed top-down with a cursor; finish(file) writes
    %   all pages into one vector PDF with exportgraphics (Append).
    %   Scale < 1 shrinks everything (text, graphics, spacing) so that more
    %   fits on a page: the page is laid out in virtual millimetres
    %   (A4 / Scale) and printed on a real A4 sheet. dw.export.onePage uses
    %   it to fit a document on exactly one page.

    properties (SetAccess = private)
        Pages = gobjects(1, 0)      % figures
        PageAxes = gobjects(1, 0)
        Width
        Height
        Y = 0                       % cursor (mm from the top)
        Diagrams = {}
        Scale = 1                   % 1 = natural size, < 1 = shrunk to fit
    end

    properties
        Translator
        Config
        Meta = struct('school', '', 'class', '', 'name', '', 'date', '')
        Kind = ''                   % text shown in the header box, e.g. "Protokoll"
        Title = ''
        Margin = struct('left', 18, 'right', 18, 'top', 14, 'bottom', 16)
        FontSize = 10
        ShowFields = true           % name / class / date line on the first page
    end

    properties (Constant)
        MM2PT = 72 / 25.4
    end

    methods
        function obj = Document(translator, orientation, scale)
            obj.Translator = translator;
            obj.Config = dw.config();
            if nargin > 2 && ~isempty(scale)
                obj.Scale = scale;
            end
            if nargin > 1 && strcmp(orientation, 'landscape')
                obj.Width = 297 / obj.Scale;
                obj.Height = 210 / obj.Scale;
            else
                obj.Width = 210 / obj.Scale;
                obj.Height = 297 / obj.Scale;
            end
            % margins stay the same on paper
            obj.Margin = structfun(@(v) v / obj.Scale, obj.Margin, 'UniformOutput', false);
        end

        function p = pt(obj, size)
            %PT Font size or line width in points on paper for a natural size.
            p = size * obj.Scale;
        end

        function h = used(obj)
            %USED Content height in mm on paper used so far (all pages).
            perPage = obj.Height - obj.Margin.top - obj.Margin.bottom;
            h = ((numel(obj.Pages) - 1) * perPage + obj.Y - obj.Margin.top) * obj.Scale;
        end

        function delete(obj)
            delete(obj.Pages(isvalid(obj.Pages)));
        end

        function w = contentWidth(obj)
            w = obj.Width - obj.Margin.left - obj.Margin.right;
        end

        function ax = page(obj)
            ax = obj.PageAxes(end);
        end

        function newPage(obj)
            % Page size in points on paper. The paper settings are used by print
            % (releases before R2025a, see finish); exportgraphics uses the figure size.
            pagePt = [obj.Width, obj.Height] * obj.Scale * obj.MM2PT;
            fig = figure('Visible', 'off', 'Units', 'points', 'Color', 'w', 'MenuBar', 'none', ...
                'ToolBar', 'none', 'Position', [0 0 pagePt], 'PaperUnits', 'points', ...
                'PaperSize', pagePt, 'PaperPositionMode', 'manual', 'PaperPosition', [0 0 pagePt], ...
                'InvertHardcopy', 'off');
            if ~isMATLABReleaseOlderThan('R2025a')
                theme(fig, 'light');
            end
            ax = axes(fig, 'Units', 'normalized', 'Position', [0 0 1 1], 'XLim', [0 obj.Width], ...
                'YLim', [0 obj.Height], 'YDir', 'reverse', 'Visible', 'off', 'NextPlot', 'add');
            patch(ax, [0 obj.Width obj.Width 0], [0 0 obj.Height obj.Height], 'w', 'EdgeColor', 'none');
            obj.Pages(end + 1) = fig;
            obj.PageAxes(end + 1) = ax;
            obj.header();
        end

        function ensure(obj, height)
            %ENSURE Start a new page if less than height mm are left.
            if isempty(obj.Pages) || obj.Y + height > obj.Height - obj.Margin.bottom
                obj.newPage();
            end
        end

        function h = text(obj, x, y, str, varargin)
            k = find(strcmp(varargin(1:2:end), 'FontSize'), 1);
            if ~isempty(k)
                varargin{2 * k} = obj.pt(varargin{2 * k});
            end
            % NOT is printed as a bar over the letter or the bracket: the text is drawn
            % without "¬" and the bars are lines over the measured characters
            [shown, spans] = dw.logic.barSpans(char(str));
            h = text(obj.page(), x, y, shown, 'Interpreter', 'none', 'FontSize', obj.pt(obj.FontSize), ...
                'Color', [0 0 0], 'VerticalAlignment', 'top', varargin{:});
            if ~isempty(spans)
                obj.drawBars(h, shown, spans);
            end
        end

        function drawBars(obj, h, shown, spans)
            %DRAWBARS Lines over the characters of a NOT (page y axis points down).
            ax = h.Parent;
            probe = text(ax, 0, 0, '', 'Interpreter', 'none', 'FontSize', h.FontSize, 'FontName', h.FontName, ...
                'FontWeight', h.FontWeight, 'Visible', 'off');
            cleanup = onCleanup(@() delete(probe));
            ext = h.Extent;
            left = ext(1);
            top = ext(2) - ext(4);                         % Extent(2) is the lower edge (y down)
            em = h.FontSize / obj.Scale / obj.MM2PT;          % font size in page units
            % each measured width holds the text margin twice: m = (2·w(n) − w(nn)) / 2
            probe.String = 'n';
            wn = probe.Extent(3);
            probe.String = 'nn';
            m = (2 * wn - probe.Extent(3)) / 2;
            at = @(i) left + m + (i > 0) * (measure(probe, shown(1:max(i, 1))) - 2 * m);
            for k = 1:size(spans, 1)
                x1 = at(spans(k, 1) - 1);
                x2 = at(spans(k, 2));
                yBar = top + em * (0.03 - 0.15 * (spans(k, 3) - 1));
                line(ax, [x1 + 0.04 * em, x2 - 0.07 * em], [yBar yBar], 'Color', h.Color, ...
                    'LineWidth', max(0.4, h.FontSize / 16));
            end
        end

        function heading(obj, str)
            obj.ensure(14);
            obj.Y = obj.Y + 2;
            obj.text(obj.Margin.left, obj.Y, str, 'FontSize', 11.5, 'FontWeight', 'bold', ...
                'Color', obj.Config.accent);
            obj.Y = obj.Y + 5.4;
            line(obj.page(), [obj.Margin.left, obj.Width - obj.Margin.right], [obj.Y obj.Y], ...
                'Color', obj.Config.accent, 'LineWidth', 0.5);
            obj.Y = obj.Y + 2.2;
        end

        function paragraph(obj, str, varargin)
            %PARAGRAPH Wrapped text over the content width (optional name-value text properties).
            opt = struct('Indent', 0, 'Bullet', '');
            props = {};
            for i = 1:2:numel(varargin)
                if isfield(opt, varargin{i})
                    opt.(varargin{i}) = varargin{i + 1};
                else
                    props = [props, varargin(i:i + 1)]; %#ok<AGROW>
                end
            end
            width = obj.contentWidth() - opt.Indent;
            lines = obj.wrap(str, width, props);
            lineH = obj.FontSize * 1.32 / obj.MM2PT;     % virtual mm (font scales with the page)
            k = find(strcmp(props(1:2:end), 'FontSize'), 1);
            if ~isempty(k)
                lineH = props{2 * k} * 1.32 / obj.MM2PT;
            end
            for i = 1:numel(lines)
                obj.ensure(lineH);
                if i == 1 && ~isempty(opt.Bullet)
                    obj.text(obj.Margin.left + opt.Indent - 4, obj.Y, opt.Bullet, props{:});
                end
                obj.text(obj.Margin.left + opt.Indent, obj.Y, lines{i}, props{:});
                obj.Y = obj.Y + lineH;
            end
            obj.Y = obj.Y + 1.2;
        end

        function lines = wrap(obj, str, width, props)
            %WRAP Break text into lines of at most width mm, measured with the real font.
            % a bar over a bracket must not break across lines: spaces inside "¬(…)" do not break
            str = char(str);
            depth = 0;
            for c = 1:numel(str)
                if c > 1 && str(c) == '(' && (str(c - 1) == '¬' || depth > 0)
                    depth = depth + 1;
                elseif str(c) == ')' && depth > 0
                    depth = depth - 1;
                elseif str(c) == ' ' && depth > 0
                    str(c) = char(160);
                end
            end
            words = strsplit(strtrim(str), ' ');
            probe = obj.text(0, 0, '', props{:}, 'Visible', 'off');
            cleanup = onCleanup(@() delete(probe));
            probe.String = 'n n';
            both = probe.Extent(3);
            probe.String = 'nn';
            space = both - probe.Extent(3);
            widths = zeros(1, numel(words));
            for i = 1:numel(words)
                probe.String = words{i};
                widths(i) = probe.Extent(3);
            end
            lines = {};
            current = '';
            used = 0;
            for i = 1:numel(words)
                if isempty(current)
                    current = words{i};
                    used = widths(i);
                elseif used + space + widths(i) <= width
                    current = [current ' ' words{i}]; %#ok<AGROW>
                    used = used + space + widths(i);
                else
                    lines{end + 1} = current; %#ok<AGROW>
                    current = words{i};
                    used = widths(i);
                end
            end
            lines{end + 1} = current;
        end

        function ax = addAxes(obj, x, y, w, h)
            %ADDAXES New axes on the current page; position in mm from the top left corner.
            ax = axes(obj.Pages(end), 'Units', 'normalized', ...
                'Position', [x / obj.Width, 1 - (y + h) / obj.Height, w / obj.Width, h / obj.Height]);
        end

        function addSchematic(obj, circuit, maxUnit)
            %ADDSCHEMATIC Circuit diagram, centred, at most maxUnit mm per grid unit.
            if nargin < 3
                maxUnit = 5;
            end
            geo = dw.draw.layout(circuit);
            ext = geo.extent;
            unit = min(maxUnit, obj.contentWidth() / (ext(3) - ext(1)));
            w = (ext(3) - ext(1)) * unit;
            h = (ext(4) - ext(2)) * unit;
            obj.ensure(h + 2);
            ax = obj.addAxes(obj.Margin.left + (obj.contentWidth() - w) / 2, obj.Y, w, h);
            dw.draw.schematic(ax, circuit, 'Unit', obj.pt(unit * obj.MM2PT), 'Accent', obj.Config.accent);
            obj.Y = obj.Y + h + 3;
        end

        function addDiagram(obj, result, varargin)
            %ADDDIAGRAM Timing diagram over the full width; long runs are wrapped into several rows.
            opt = struct('Blank', {{}}, 'LabelMode', 'both', 'LevelNames', '01', 'MinStep', 4.2, ...
                'BusFormat', 'dec', 'RowHeight', [], 'Guides', {{}}, 'Wrong', struct());
            for i = 1:2:numel(varargin)
                opt.(varargin{i}) = varargin{i + 1};
            end
            style = dw.ui.TimingDiagram.style('print', obj.Config.accent);
            if ~isempty(opt.RowHeight)
                style.rowHeight = opt.RowHeight;
            end
            traces = result.traces;
            height = dw.ui.TimingDiagram.preferredHeight(traces, style) / obj.MM2PT;   % virtual mm
            for f = ["fontSize", "traceWidth", "gridWidth", "frameWidth", "rowHeight", "groupGap"]
                style.(f) = obj.pt(style.(f));
            end
            width = obj.contentWidth();
            perRow = max(8, floor((width - 26) / opt.MinStep));
            nRows = ceil(result.steps / perRow);
            perRow = ceil(result.steps / nRows);
            for r = 1:nRows
                obj.ensure(height + 4);
                if nRows > 1
                    obj.text(obj.Margin.left, obj.Y, obj.Translator.t('diagram.continued', ...
                        (r - 1) * perRow, min(r * perRow, result.steps) - 1), 'FontSize', 8, 'FontAngle', 'italic');
                    obj.Y = obj.Y + 4;
                end
                ax = obj.addAxes(obj.Margin.left, obj.Y, width, height);
                d = dw.ui.TimingDiagram(ax, 'Style', style, 'Blank', opt.Blank, 'LabelMode', opt.LabelMode, ...
                    'LevelNames', opt.LevelNames, 'BusFormat', opt.BusFormat, 'ShowValue', false, ...
                    'Guides', opt.Guides, 'Wrong', opt.Wrong, ...
                    'StepLabel', obj.Translator.t('diagram.step'));
                d.setData(result);
                d.setView((r - 1) * perRow, r * perRow);
                obj.Diagrams{end + 1} = d;
                obj.Y = obj.Y + height + 4;
            end
            hatched = any(arrayfun(@(t) any(t.hatch) && ~any(strcmp(t.id, opt.Blank)), traces));
            if hatched && isempty(fieldnames(opt.Wrong))
                obj.text(obj.Margin.left, obj.Y - 2, obj.Translator.t('diagram.hatchLegend'), ...
                    'FontSize', 8, 'FontAngle', 'italic');
                obj.Y = obj.Y + 3;
            end
        end

        function addTable(obj, header, rows, widths)
            %ADDTABLE Table drawn as graphics. widths: relative column widths.
            widths = widths / sum(widths) * obj.contentWidth();
            x = obj.Margin.left + [0, cumsum(widths)];
            rowH = 5.6;
            ax = [];
            for r = 0:size(rows, 1)
                if r == 0 || obj.Y + rowH > obj.Height - obj.Margin.bottom
                    obj.ensure(rowH * 2);
                    ax = obj.page();
                    patch(ax, [x(1) x(end) x(end) x(1)], obj.Y + [0 0 rowH rowH], [0.92 0.92 0.92], ...
                        'EdgeColor', 'none');
                    for c = 1:numel(header)
                        obj.text(x(c) + 1.2, obj.Y + 1.2, header{c}, 'FontWeight', 'bold', 'FontSize', 9);
                    end
                    line(ax, x([1 end]), [obj.Y obj.Y], 'Color', 'k', 'LineWidth', 0.6);
                    obj.Y = obj.Y + rowH;
                    line(ax, x([1 end]), [obj.Y obj.Y], 'Color', 'k', 'LineWidth', 0.6);
                end
                if r > 0
                    for c = 1:size(rows, 2)
                        obj.text(x(c) + 1.2, obj.Y + 1.2, rows{r, c}, 'FontSize', 9);
                    end
                    obj.Y = obj.Y + rowH;
                    line(ax, x([1 end]), [obj.Y obj.Y], 'Color', [0.4 0.4 0.4], 'LineWidth', 0.3);
                end
            end
            obj.Y = obj.Y + 3;
        end

        function addTruthTable(obj, tt, values, levelNames, wrong)
            %ADDTRUTHTABLE Truth table as graphics. values: 2^n-by-m with NaN for cells left empty.
            if nargin < 5
                wrong = false(size(values));
            end
            nIn = size(tt.in, 2);
            nCol = nIn + size(values, 2);
            names = [tt.inputNames, tt.outputNames];
            colW = min(16, obj.contentWidth() / nCol);
            rowH = 5.4;
            x0 = obj.Margin.left + (obj.contentWidth() - colW * nCol) / 2;
            ax = [];
            for r = 0:size(tt.in, 1)
                if r == 0 || obj.Y + rowH > obj.Height - obj.Margin.bottom
                    obj.ensure(rowH * 3);
                    ax = obj.page();
                    patch(ax, x0 + [0 nCol nCol 0] * colW, obj.Y + [0 0 rowH rowH], [0.92 0.92 0.92], 'EdgeColor', 'none');
                    for c = 1:nCol
                        obj.text(x0 + (c - 0.5) * colW, obj.Y + 1.1, names{c}, 'FontWeight', 'bold', 'FontSize', 9, ...
                            'HorizontalAlignment', 'center');
                    end
                    top = obj.Y;
                    line(ax, x0 + [0 nCol] * colW, [obj.Y obj.Y], 'Color', 'k', 'LineWidth', 0.6);
                    obj.Y = obj.Y + rowH;
                    line(ax, x0 + [0 nCol] * colW, [obj.Y obj.Y], 'Color', 'k', 'LineWidth', 0.6);
                end
                if r > 0
                    row = [tt.in(r, :), values(r, :)];
                    for c = 1:nCol
                        if ~isnan(row(c))
                            obj.text(x0 + (c - 0.5) * colW, obj.Y + 1.1, levelNames(row(c) + 1), 'FontSize', 9, ...
                                'HorizontalAlignment', 'center');
                        end
                        if c > nIn && wrong(r, c - nIn)
                            line(ax, x0 + (c - [0.85 0.15]) * colW, obj.Y + [0.8 rowH - 0.8], 'Color', 'k', 'LineWidth', 0.5);
                            line(ax, x0 + (c - [0.15 0.85]) * colW, obj.Y + [0.8 rowH - 0.8], 'Color', 'k', 'LineWidth', 0.5);
                        end
                    end
                    obj.Y = obj.Y + rowH;
                    line(ax, x0 + [0 nCol] * colW, [obj.Y obj.Y], 'Color', [0.4 0.4 0.4], 'LineWidth', 0.3);
                end
                line(ax, x0 + [nIn nIn] * colW, [top obj.Y], 'Color', 'k', 'LineWidth', 0.6);
                for c = [0:nIn - 1, nIn + 1:nCol]
                    line(ax, x0 + [c c] * colW, [obj.Y - rowH, obj.Y], 'Color', [0.4 0.4 0.4], 'LineWidth', 0.3);
                end
            end
            obj.Y = obj.Y + 3;
        end

        function addLines(obj, count)
            %ADDLINES Ruled lines for handwritten notes.
            for i = 1:count
                obj.ensure(8);
                obj.Y = obj.Y + 8;
                line(obj.page(), [obj.Margin.left, obj.Width - obj.Margin.right], [obj.Y obj.Y], ...
                    'Color', [0.35 0.35 0.35], 'LineWidth', 0.3);
            end
            obj.Y = obj.Y + 3;
        end

        function file = finish(obj, file)
            %FINISH Add footers with page numbers and write the PDF.
            info = dw.version();
            n = numel(obj.Pages);
            for i = 1:n
                ax = obj.PageAxes(i);
                y = obj.Height - obj.Margin.bottom + 4 / obj.Scale;   % footer keeps its size on paper
                line(ax, [obj.Margin.left, obj.Width - obj.Margin.right], [y y], 'Color', [0 0 0], 'LineWidth', 0.4);
                text(ax, obj.Margin.left, y + 1.5 / obj.Scale, sprintf('%s %s', info.name, info.version), ...
                    'Interpreter', 'none', 'FontSize', 8, 'VerticalAlignment', 'top', 'Color', [0 0 0]);
                text(ax, obj.Width - obj.Margin.right, y + 1.5 / obj.Scale, obj.Translator.t('pdf.page', i, n), ...
                    'Interpreter', 'none', 'FontSize', 8, 'VerticalAlignment', 'top', ...
                    'HorizontalAlignment', 'right', 'Color', [0 0 0]);
            end
            if isfile(file)
                delete(file);
            end
            if ~isMATLABReleaseOlderThan('R2025a')
                for i = 1:n          % page = figure = A4, no padding
                    exportgraphics(obj.Pages(i), file, 'ContentType', 'vector', 'Append', i > 1, 'Padding', 'figure');
                end
            elseif n == 1
                % Before R2025a exportgraphics adds a margin of its own and the page
                % size is not exact; print uses the paper settings (exactly A4).
                print(obj.Pages(1), file, '-dpdf', '-painters');
            else
                % several pages: only exportgraphics can append (page size may differ slightly)
                for i = 1:n
                    exportgraphics(obj.Pages(i), file, 'ContentType', 'vector', 'Append', i > 1);
                end
            end
            delete(obj.Pages(isvalid(obj.Pages)));
        end
    end

    methods (Access = private)
        function header(obj)
            ax = obj.page();
            tr = obj.Translator;
            m = obj.Margin;
            right = obj.Width - m.right;
            y = m.top;
            first = numel(obj.Pages) == 1;
            % kind box in the accent colour
            kindText = text(ax, m.left + 2.5, y + 4, obj.Kind, 'Interpreter', 'none', 'FontSize', obj.pt(11), ...
                'FontWeight', 'bold', 'Color', 'w', 'VerticalAlignment', 'middle');
            boxW = kindText.Extent(3) + 5;
            box = patch(ax, m.left + [0 boxW boxW 0], y + [0 0 8 8], obj.Config.accent, 'EdgeColor', 'none');
            uistack(box, 'bottom');
            uistack(box, 'up');             % above the white page background
            titleText = text(ax, m.left + boxW + 3, y + 4, dw.logic.toUnicode(obj.Title), 'Interpreter', 'none', 'FontSize', obj.pt(13), ...
                'FontWeight', 'bold', 'Color', [0 0 0], 'VerticalAlignment', 'middle');
            school = obj.Meta.school;
            if isempty(school)
                school = obj.Config.school;
            end
            logoW = 0;
            if ~isempty(obj.Config.logo)
                logoFile = fullfile(dw.root(), obj.Config.logo);
                if isfile(logoFile)
                    [img, ~, alpha] = imread(logoFile);
                    logoH = 8;
                    logoW = logoH * size(img, 2) / size(img, 1);
                    logoAx = obj.addAxes(right - logoW, y, logoW, logoH);
                    hImg = image(logoAx, img);
                    if ~isempty(alpha)
                        hImg.AlphaData = alpha;
                    end
                    axis(logoAx, 'off', 'image');
                    logoW = logoW + 3;
                end
            end
            schoolText = text(ax, right - logoW, y + 4, school, 'Interpreter', 'none', 'FontSize', obj.pt(9), 'Color', [0 0 0], ...
                'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle');
            % a long title must not run into the school name or over the edge:
            % smaller type down to 9 pt, then shortened with an ellipsis
            free = right - logoW - m.left - boxW - 3;
            if ~isempty(school)
                free = free - schoolText.Extent(3) - 4;
            end
            while titleText.Extent(3) > free && titleText.FontSize > obj.pt(9) + 1e-9
                titleText.FontSize = max(obj.pt(9), titleText.FontSize - obj.pt(0.5));
            end
            full = char(obj.Title);
            n = numel(full);
            while titleText.Extent(3) > free && n > 1
                n = n - 1;
                titleText.String = [strtrim(full(1:n)) '…'];
            end
            y = y + 9.5;
            line(ax, [m.left right], [y y], 'Color', obj.Config.accent, 'LineWidth', 1.0);
            if first && obj.ShowFields
                y = y + 3.5;
                fields = {tr.t('pdf.name'), obj.Meta.name, 0.46; tr.t('pdf.class'), obj.Meta.class, 0.24; ...
                    tr.t('pdf.date'), obj.Meta.date, 0.30};
                x = m.left;
                for i = 1:size(fields, 1)
                    w = fields{i, 3} * obj.contentWidth();
                    label = text(ax, x, y, [fields{i, 1} ':'], 'Interpreter', 'none', 'FontSize', obj.pt(9), ...
                        'Color', [0 0 0], 'VerticalAlignment', 'top');
                    lx = x + label.Extent(3) + 1.5;
                    if isempty(fields{i, 2})
                        line(ax, [lx, x + w - 4], [y + 4 y + 4], 'Color', [0 0 0], 'LineWidth', 0.3);
                    else
                        text(ax, lx, y, fields{i, 2}, 'Interpreter', 'none', 'FontSize', obj.pt(9), ...
                            'Color', [0 0 0], 'VerticalAlignment', 'top');
                    end
                    x = x + w;
                end
                y = y + 7;
            else
                y = y + 3;
            end
            obj.Y = y;
        end
    end
end

function w = measure(probe, str)
probe.String = str;
w = probe.Extent(3);
end
