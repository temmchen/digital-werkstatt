classdef LogicView < handle
    %LOGICVIEW Tab "Schaltfunktion": an equation or a truth table becomes a circuit;
    %   the truth table is then run through row by row (animation) with schematic,
    %   table and timing diagram side by side. Same area as web/js/ui/logic.js.

    properties (SetAccess = private)
        App
        Mode = 'equation'       % 'equation' | 'table'
        Text = 'Q = A ∧ B̅ ∨ C'      % NOT as a bar, as written in class
        Kind = 'min'            % circuit from the simplified equation or the normal form
        Order = 'binary'        % 'binary' | 'gray'
        Speed = 1               % seconds per row
        Spec = struct('inputs', {{'A', 'B', 'C'}}, 'outputs', {{'Q'}}, 'cols', {{'01011101'}})
        Result = []             % circuit, table, lines, origin
        K = 0                   % current step of the run
        Sequence = []           % rows in run order (0-based)
        Sim = []
        Net = []
        Message = ''
    end

    properties (Access = private)
        UI = struct()
        Diagram = []
        Geo = []
        Timer = []
    end

    methods
        function obj = LogicView(app)
            obj.App = app;
        end

        function delete(obj)
            obj.stop();
        end

        function detach(obj)
            obj.stop();
            obj.UI = struct();
            obj.Diagram = [];
            obj.Geo = [];
        end

        function build(obj, parent)
            app = obj.App;
            f = @(n) app.fs(n);
            t = @(varargin) app.t(varargin{:});
            grid = uigridlayout(parent, [2 3], 'ColumnWidth', {'1.15x', '0.75x', '1.3x'}, 'RowHeight', {'1x', '1x'}, ...
                'Padding', [6 6 6 6], 'RowSpacing', 6, 'ColumnSpacing', 6);

            % --- input -----------------------------------------------------------------
            src = uipanel(grid, 'Title', t('logic.input'), 'FontSize', f(12), 'FontWeight', 'bold');
            sg = uigridlayout(src, [8 1], 'RowHeight', {'fit', f(54), f(30), 'fit', 'fit', 'fit', 'fit', '1x'}, ...
                'Padding', [6 6 6 6], 'RowSpacing', 4);
            obj.UI.source = sg;
            modeBar = uigridlayout(sg, [1 2], 'ColumnWidth', {'fit', 'fit'}, 'Padding', [0 0 0 0]);
            obj.UI.modeEq = uibutton(modeBar, 'state', 'Text', t('logic.modeEquation'), 'FontSize', f(12), ...
                'ValueChangedFcn', @(~, ~) obj.setMode('equation'));
            obj.UI.modeTable = uibutton(modeBar, 'state', 'Text', t('logic.modeTable'), 'FontSize', f(12), ...
                'ValueChangedFcn', @(~, ~) obj.setMode('table'));
            obj.UI.text = uitextarea(sg, 'Value', strsplit(obj.Text, newline), 'FontSize', f(15), 'FontName', dw.ui.barFont(), ...
                'ValueChangedFcn', @(src, ~) obj.setText(strjoin(src.Value, newline)), ...
                'ValueChangingFcn', @(~, ev) obj.showPreview(strjoin(cellstr(ev.Value), newline)));
            obj.UI.preview = dw.ui.richText(sg);     % the equation as written in class: NOT as a bar
            obj.UI.ops = uigridlayout(sg, [1 7], 'ColumnWidth', [repmat({f(36)}, 1, 6), {'1x'}], 'Padding', [0 0 0 0], 'ColumnSpacing', 3);
            ops = {'¬', '∧', '∨', '⊕', '(', ')'};
            opNames = {'not', 'and', 'or', 'xor', 'lpar', 'rpar'};
            for i = 1:numel(ops)
                op = ops{i};
                label = op;
                if i == 1, label = ['X' char(773)]; end     % NOT is a bar, as in class
                uibutton(obj.UI.ops, 'Text', label, 'FontSize', f(15), 'FontWeight', 'bold', 'Tooltip', t(['logic.op_' opNames{i}]), ...
                    'ButtonPushedFcn', @(~, ~) obj.insert(op));
            end
            uilabel(obj.UI.ops, 'Text', t('logic.syntax'), 'FontSize', f(10), 'WordWrap', 'on');
            obj.UI.tableBar = uigridlayout(sg, [2 5], 'ColumnWidth', {'fit', f(54), 'fit', f(54), '1x'}, ...
                'RowHeight', {'fit', 'fit'}, 'Padding', [0 0 0 0], 'ColumnSpacing', 4, 'RowSpacing', 4);
            uilabel(obj.UI.tableBar, 'Text', [t('logic.nInputs') ':'], 'FontSize', f(12));
            obj.UI.nIn = uispinner(obj.UI.tableBar, 'Limits', [1 5], 'Value', numel(obj.Spec.inputs), 'FontSize', f(12), ...
                'RoundFractionalValues', 'on', 'ValueChangedFcn', @(src, ~) obj.resizeSpec(src.Value, numel(obj.Spec.outputs)));
            uilabel(obj.UI.tableBar, 'Text', [t('logic.nOutputs') ':'], 'FontSize', f(12));
            obj.UI.nOut = uispinner(obj.UI.tableBar, 'Limits', [1 3], 'Value', numel(obj.Spec.outputs), 'FontSize', f(12), ...
                'RoundFractionalValues', 'on', 'ValueChangedFcn', @(src, ~) obj.resizeSpec(numel(obj.Spec.inputs), src.Value));
            clearBtn = uibutton(obj.UI.tableBar, 'Text', t('logic.clearTable'), 'FontSize', f(11), 'ButtonPushedFcn', @(~, ~) obj.clearTable());
            clearBtn.Layout.Row = 1;
            clearBtn.Layout.Column = 5;
            nameLabel = uilabel(obj.UI.tableBar, 'Text', [t('logic.name') ':'], 'FontSize', f(12));
            nameLabel.Layout.Row = 2;
            nameLabel.Layout.Column = 1;
            obj.UI.names = uieditfield(obj.UI.tableBar, 'Value', obj.namesText(), 'FontSize', f(12), ...
                'Tooltip', 'A B C | Q', 'ValueChangedFcn', @(src, ~) obj.setNames(src.Value));
            obj.UI.names.Layout.Row = 2;
            obj.UI.names.Layout.Column = [2 5];
            actions = uigridlayout(sg, [1 3], 'ColumnWidth', {'fit', 'fit', 'fit'}, 'Padding', [0 0 0 0], 'ColumnSpacing', 5);
            obj.UI.actions = actions;
            uibutton(actions, 'Text', t('logic.generate'), 'FontSize', f(12), 'FontWeight', 'bold', 'ButtonPushedFcn', @(~, ~) obj.generate());
            obj.UI.kindLabel = uilabel(actions, 'Text', [t('logic.kind') ':'], 'FontSize', f(12));
            obj.UI.kind = uidropdown(actions, 'Items', {t('logic.kindMin'), t('logic.kindDnf')}, 'ItemsData', {'min', 'dnf'}, ...
                'Value', obj.Kind, 'FontSize', f(12), 'ValueChangedFcn', @(src, ~) obj.setKind(src.Value));
            obj.UI.message = uilabel(sg, 'Text', '', 'FontSize', f(12), 'FontColor', [0.70 0.10 0.10], 'WordWrap', 'on');
            obj.UI.lower = uigridlayout(sg, [1 1], 'Padding', [0 0 0 0]);
            obj.UI.editTable = uitable(obj.UI.lower, 'FontSize', f(13), 'RowName', {}, 'CellEditCallback', @(~, evt) obj.cellEdited(evt));
            obj.UI.equations = dw.ui.richText(obj.UI.lower);      % NOT as a bar, also over brackets
            % both tables share the one cell; only one of them is visible
            obj.UI.equations.Layout.Row = 1;
            obj.UI.equations.Layout.Column = 1;

            % --- truth table -------------------------------------------------------------
            tp = uipanel(grid, 'Title', t('pdf.truthTable'), 'FontSize', f(12), 'FontWeight', 'bold');
            tg = uigridlayout(tp, [1 1], 'Padding', [4 4 4 4]);
            obj.UI.table = uitable(tg, 'FontSize', f(13), 'RowName', {}, 'ColumnEditable', false);

            % --- schematic -----------------------------------------------------------------
            sp = uipanel(grid, 'Title', t('pdf.circuit'), 'FontSize', f(12), 'FontWeight', 'bold');
            sgr = uigridlayout(sp, [1 1], 'Padding', [2 2 2 2]);
            obj.UI.ax = uiaxes(sgr);
            obj.UI.ax.Toolbar.Visible = 'off';
            disableDefaultInteractivity(obj.UI.ax);

            % --- run through the table -----------------------------------------------------
            rp = uipanel(grid, 'Title', t('logic.run'), 'FontSize', f(12), 'FontWeight', 'bold');
            rp.Layout.Row = 2;
            rp.Layout.Column = [1 3];
            rg = uigridlayout(rp, [3 1], 'RowHeight', {'fit', 'fit', '1x'}, 'Padding', [6 4 6 4], 'RowSpacing', 3);
            bar = uigridlayout(rg, [1 11], 'ColumnWidth', {'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', '1x', 'fit'}, ...
                'Padding', [0 0 0 0], 'ColumnSpacing', 5);
            uibutton(bar, 'Text', '⏮', 'FontSize', f(13), 'Tooltip', t('logic.first'), 'ButtonPushedFcn', @(~, ~) obj.go(0));
            uibutton(bar, 'Text', '◀', 'FontSize', f(13), 'Tooltip', t('logic.back'), 'ButtonPushedFcn', @(~, ~) obj.go(obj.K - 1));
            obj.UI.play = uibutton(bar, 'Text', '', 'FontSize', f(13), 'FontWeight', 'bold', 'ButtonPushedFcn', @(~, ~) obj.togglePlay());
            uibutton(bar, 'Text', '▶', 'FontSize', f(13), 'Tooltip', t('logic.forward'), 'ButtonPushedFcn', @(~, ~) obj.go(obj.K + 1));
            uibutton(bar, 'Text', '⏭', 'FontSize', f(13), 'Tooltip', t('logic.last'), 'ButtonPushedFcn', @(~, ~) obj.go(obj.steps() - 1));
            uilabel(bar, 'Text', [t('logic.speed') ':'], 'FontSize', f(12));
            uidropdown(bar, 'Items', {'0,5×', '1×', '2×', '4×'}, 'ItemsData', {2, 1, 0.5, 0.25}, 'Value', obj.Speed, 'FontSize', f(12), ...
                'ValueChangedFcn', @(src, ~) obj.setSpeed(src.Value));
            uilabel(bar, 'Text', [t('logic.order') ':'], 'FontSize', f(12));
            uidropdown(bar, 'Items', {t('logic.orderBinary'), t('logic.orderGray')}, 'ItemsData', {'binary', 'gray'}, ...
                'Value', obj.Order, 'FontSize', f(12), 'ValueChangedFcn', @(src, ~) obj.setOrder(src.Value));
            uilabel(bar, 'Text', '');
            obj.UI.open = uibutton(bar, 'Text', t('logic.openWorkshop'), 'FontSize', f(12), 'ButtonPushedFcn', @(~, ~) obj.openInWorkshop());
            obj.UI.row = uilabel(rg, 'Text', '', 'FontSize', f(13), 'WordWrap', 'on');
            axD = uiaxes(rg);
            obj.Diagram = dw.ui.TimingDiagram(axD, 'Style', app.diagramStyle(), 'LevelNames', app.LevelNames, ...
                'LabelMode', 'name', 'ShowValue', false, 'StepLabel', app.t('diagram.step'));

            obj.applyMode();
            obj.fillTableEditor();
            obj.updatePlay();
            if isempty(obj.Result)
                obj.generate();
            else
                obj.show();
            end
        end

        function resize(obj)
            if ~isempty(obj.Result) && isfield(obj.UI, 'ax') && isvalid(obj.UI.ax)
                obj.renderRun();
            end
        end

        % ----- input -----------------------------------------------------------------------
        function setMode(obj, mode)
            obj.Mode = mode;
            obj.applyMode();
        end

        function setText(obj, text)
            text = dw.logic.toBars(text);      % NOT typed as ¬ ! ~ ' becomes a bar
            obj.Text = text;
            if isfield(obj.UI, 'text') && isvalid(obj.UI.text)
                obj.UI.text.Value = strsplit(text, newline);
            end
            obj.showPreview(text);
        end

        function showPreview(obj, text)
            %SHOWPREVIEW The typed equations with NOT as a bar (also A̅ typed with a bar).
            if ~isfield(obj.UI, 'preview') || ~isvalid(obj.UI.preview), return, end
            lines = strtrim(strsplit(strrep(dw.logic.fromBars(text), ';', newline), newline));
            lines = lines(~cellfun(@isempty, lines));
            if isempty(lines), lines = {''}; end
            dw.ui.richText(obj.UI.preview, strjoin(lines, '   ·   '), 'FontSize', obj.App.fs(15), ...
                'Color', obj.App.Config.accent, 'Scroll', false);
        end

        function setKind(obj, kind)
            obj.Kind = kind;
        end

        function insert(obj, op)
            current = strjoin(obj.UI.text.Value, newline);
            if strcmp(op, '¬')
                obj.setText(dw.logic.toBars(current, 'last'));   % bar over the name or bracket at the end
            else
                obj.setText([current op]);
            end
            focus(obj.UI.text);
        end

        function resizeSpec(obj, n, m)
            letters = 'ABCDEF';
            sp = obj.Spec;
            inputs = cell(1, n);
            for i = 1:n
                if i <= numel(sp.inputs), inputs{i} = sp.inputs{i}; else, inputs{i} = letters(i); end
            end
            outputs = cell(1, m);
            for j = 1:m
                if j <= numel(sp.outputs)
                    outputs{j} = sp.outputs{j};
                elseif m == 1
                    outputs{j} = 'Q';
                else
                    outputs{j} = sprintf('Q%d', j);
                end
            end
            if m > 1 && strcmp(outputs{1}, 'Q'), outputs{1} = 'Q1'; end
            cols = cell(1, m);
            for j = 1:m
                if j <= numel(sp.cols) && numel(sp.cols{j}) == 2 ^ n
                    cols{j} = sp.cols{j};
                else
                    cols{j} = repmat('0', 1, 2 ^ n);
                end
            end
            obj.Spec = struct('inputs', {inputs}, 'outputs', {outputs}, 'cols', {cols});
            obj.fillTableEditor();
        end

        function setNames(obj, text)
            %SETNAMES "A B C | Q" or "A B C Q": input names, then output names.
            parts = strsplit(strtrim(text), '|');
            sp = obj.Spec;
            words = strsplit(strtrim(strjoin(parts, ' ')));
            n = numel(sp.inputs);
            m = numel(sp.outputs);
            if numel(parts) == 2
                ins = strsplit(strtrim(parts{1}));
                outs = strsplit(strtrim(parts{2}));
            else
                ins = words(1:min(n, numel(words)));
                outs = words(min(n, numel(words)) + 1:end);
            end
            for i = 1:min(n, numel(ins)), if ~isempty(ins{i}), sp.inputs{i} = ins{i}; end, end
            for j = 1:min(m, numel(outs)), if ~isempty(outs{j}), sp.outputs{j} = outs{j}; end, end
            obj.Spec = sp;
            obj.fillTableEditor();
        end

        function setCell(obj, row, output, value)
            %SETCELL Value '0', '1' or 'x' of an output in a row (1-based).
            obj.Spec.cols{output}(row) = value;
            obj.fillTableEditor();
        end

        function clearTable(obj)
            obj.Spec.cols = cellfun(@(c) repmat('0', 1, numel(c)), obj.Spec.cols, 'UniformOutput', false);
            obj.fillTableEditor();
        end

        % ----- results ---------------------------------------------------------------------
        function ok = generate(obj)
            app = obj.App;
            ok = false;
            try
                if strcmp(obj.Mode, 'equation')
                    r = dw.logic.fromEquations(obj.Text);
                else
                    r = dw.logic.fromTable(obj.Spec.inputs, obj.Spec.outputs, obj.Spec.cols, obj.Kind);
                end
                given = arrayfun(@(e) dw.logic.format(e.ast), r.equations, 'UniformOutput', false);
                obj.setResult(r.circuit, given, obj.Mode);
                if strcmp(obj.Mode, 'equation')
                    n = numel(r.table.inputs);
                    if n >= 1 && n <= 5 && numel(r.table.outputs) <= 3
                        cols = arrayfun(@(j) char('0' + r.table.out(:, j).'), 1:numel(r.table.outputs), 'UniformOutput', false);
                        obj.Spec = struct('inputs', {r.table.inputs}, 'outputs', {r.table.outputs}, 'cols', {cols});
                        obj.fillTableEditor();
                    end
                end
                obj.Message = '';
                ok = true;
            catch err
                if ~strcmp(err.identifier, 'dw:logic:error'), rethrow(err); end
                info = dw.logic.errorInfo(err);
                obj.Message = app.t(info.key, info.args{:});
                if info.pos >= 0
                    obj.Message = [obj.Message ' ' app.t('logic.atPos', info.pos + 1)];
                end
            end
            if isfield(obj.UI, 'message') && isvalid(obj.UI.message)
                obj.UI.message.Text = obj.Message;
            end
            if ok, obj.show(); end
        end

        function ok = showCircuit(obj, circuit)
            %SHOWCIRCUIT A circuit from the workshop or the workbench (combinational only).
            circuit = dw.io.normalizeCircuit(circuit);
            tt = dw.exercise.truthTable(circuit);
            ok = tt.valid;
            if ~ok, return, end
            given = cellfun(@(id) dw.sim.expression(circuit, id), tt.outputs, 'UniformOutput', false);
            obj.setResult(circuit, given, 'circuit');
            obj.Message = '';
            if isfield(obj.UI, 'message') && isvalid(obj.UI.message)
                obj.UI.message.Text = '';
                obj.show();
            end
        end

        % ----- running through the table ---------------------------------------------------
        function togglePlay(obj)
            if isempty(obj.Timer), obj.play(); else, obj.stop(); end
        end

        function play(obj)
            if isempty(obj.Result), return, end
            obj.stop();
            if obj.K >= obj.steps() - 1, obj.go(0); end
            obj.Timer = timer('ExecutionMode', 'fixedSpacing', 'Period', obj.Speed, 'StartDelay', obj.Speed, ...
                'TimerFcn', @(~, ~) obj.tick(), 'Name', 'DigitalWerkstattTable');
            start(obj.Timer);
            obj.updatePlay();
        end

        function stop(obj)
            if ~isempty(obj.Timer) && isvalid(obj.Timer)
                stop(obj.Timer);
                delete(obj.Timer);
            end
            obj.Timer = [];
            obj.updatePlay();
        end

        function n = steps(obj)
            n = numel(obj.Sequence);
        end

        function go(obj, k)
            if isempty(obj.Result), return, end
            obj.K = max(0, min(obj.steps() - 1, round(k)));
            obj.renderRun();
        end

        function setSpeed(obj, seconds)
            obj.Speed = seconds;
            if ~isempty(obj.Timer), obj.play(); end
        end

        function setOrder(obj, order)
            obj.Order = order;
            obj.prepareRun();
            obj.go(0);
        end

        function openInWorkshop(obj)
            if isempty(obj.Result), return, end
            obj.stop();
            obj.App.Workshop.loadCircuit(obj.Result.circuit);
            obj.App.selectTab('workshop');
        end
    end

    methods (Access = private)
        function applyMode(obj)
            if ~isfield(obj.UI, 'modeEq') || ~isvalid(obj.UI.modeEq), return, end
            eq = strcmp(obj.Mode, 'equation');
            obj.UI.modeEq.Value = eq;
            obj.UI.modeTable.Value = ~eq;
            obj.UI.text.Visible = eq;
            obj.UI.preview.Visible = eq;
            obj.UI.ops.Visible = eq;
            obj.UI.tableBar.Visible = ~eq;
            obj.UI.kind.Visible = ~eq;
            obj.UI.kindLabel.Visible = ~eq;
            obj.UI.editTable.Visible = ~eq;
            obj.UI.equations.Visible = eq;
            % hidden components keep their place in a grid: give them no width
            f = @(n) obj.App.fs(n);
            if eq
                obj.UI.actions.ColumnWidth = {'fit', 0, 0};
                obj.UI.source.RowHeight = {'fit', f(54), f(30), 'fit', 0, 'fit', 'fit', '1x'};
            else
                obj.UI.actions.ColumnWidth = {'fit', 'fit', 'fit'};
                obj.UI.source.RowHeight = {'fit', 0, 0, 0, 'fit', 'fit', 'fit', '1x'};
            end
        end

        function text = namesText(obj)
            text = [strjoin(obj.Spec.inputs, ' ') ' | ' strjoin(obj.Spec.outputs, ' ')];
        end

        function fillTableEditor(obj)
            if ~isfield(obj.UI, 'editTable') || ~isvalid(obj.UI.editTable), return, end
            sp = obj.Spec;
            n = numel(sp.inputs);
            m = numel(sp.outputs);
            names = obj.App.LevelNames;
            data = cell(2 ^ n, n + m);
            for r = 0:2 ^ n - 1
                for i = 1:n
                    data{r + 1, i} = names(bitget(r, n - i + 1) + 1);
                end
                for j = 1:m
                    v = sp.cols{j}(r + 1);
                    if v == 'x', data{r + 1, n + j} = '×'; else, data{r + 1, n + j} = names(v - '0' + 1); end
                end
            end
            t = obj.UI.editTable;
            t.Data = data;
            t.ColumnName = [sp.inputs, sp.outputs];
            t.ColumnEditable = [false(1, n), true(1, m)];
            t.ColumnFormat = [repmat({'char'}, 1, n), repmat({{names(1), names(2), '×'}}, 1, m)];
            t.Tooltip = obj.App.t('logic.tableHint');
            obj.UI.nIn.Value = n;
            obj.UI.nOut.Value = m;
            obj.UI.names.Value = obj.namesText();
        end

        function cellEdited(obj, evt)
            n = numel(obj.Spec.inputs);
            j = evt.Indices(2) - n;
            if j < 1, return, end
            names = obj.App.LevelNames;
            v = 'x';
            if strcmp(evt.NewData, names(1)), v = '0'; elseif strcmp(evt.NewData, names(2)), v = '1'; end
            obj.setCell(evt.Indices(1), j, v);
        end

        function setResult(obj, circuit, given, origin)
            obj.stop();
            circuit = dw.io.normalizeCircuit(circuit);
            tt = dw.exercise.truthTable(circuit);
            % generated circuits may hold constant inputs: they are not table columns
            isConst = cellfun(@(id) strcmp(circuit.inputs{strcmp(cellfun(@(x) x.id, circuit.inputs, 'UniformOutput', false), id)}.type, 'const'), tt.inputs);
            cols = find(~isConst);
            n = numel(cols);
            table = struct('inputs', {tt.inputs(cols)}, 'inputNames', {tt.inputNames(cols)}, 'outputs', {tt.outputs}, ...
                'outputNames', {tt.outputNames}, 'in', zeros(2 ^ n, n), 'out', zeros(2 ^ n, numel(tt.outputs)));
            constVal = zeros(1, numel(tt.inputs));
            for i = find(isConst)
                inp = circuit.inputs{strcmp(cellfun(@(x) x.id, circuit.inputs, 'UniformOutput', false), tt.inputs{i})};
                constVal(i) = isfield(inp, 'value') && ~isempty(inp.value) && inp.value ~= 0;
            end
            for r = 0:2 ^ n - 1
                bits = bitget(r, n:-1:1);
                if n == 0, bits = zeros(1, 0); end
                table.in(r + 1, :) = bits;
                if isempty(tt.in)
                    continue
                end
                match = all(tt.in(:, cols) == bits, 2) & all(tt.in(:, isConst) == constVal(isConst), 2);
                hit = find(match, 1);
                if isempty(hit), hit = 1; end
                table.out(r + 1, :) = tt.out(hit, :);
            end
            lines = struct('name', {}, 'given', {}, 'dnf', {}, 'min', {});
            for j = 1:numel(tt.outputs)
                values = char('0' + table.out(:, j).');
                lines(j).name = tt.outputNames{j};
                if j <= numel(given), lines(j).given = given{j}; else, lines(j).given = ''; end
                lines(j).dnf = dw.logic.format(dw.logic.sumOfProducts(dw.logic.canonical(values, n), table.inputNames));
                lines(j).min = dw.logic.format(dw.logic.sumOfProducts(dw.logic.minimize(values, n), table.inputNames));
            end
            obj.Result = struct('circuit', circuit, 'table', table, 'lines', lines, 'origin', origin);
            obj.prepareRun();
            obj.K = 0;
        end

        function prepareRun(obj)
            if isempty(obj.Result), return, end
            tb = obj.Result.table;
            n = numel(tb.inputs);
            obj.Sequence = dw.logic.rowOrder(n, obj.Order);
            stim = struct();
            for i = 1:n
                stim.(tb.inputs{i}) = char('0' + bitget(obj.Sequence, n - i + 1));
            end
            obj.Sim = dw.sim.simulate(obj.Result.circuit, stim, numel(obj.Sequence));
            obj.Net = dw.sim.compile(obj.Result.circuit);
        end

        function show(obj)
            if ~isfield(obj.UI, 'table') || ~isvalid(obj.UI.table) || isempty(obj.Result), return, end
            app = obj.App;
            res = obj.Result;
            tb = res.table;
            names = app.LevelNames;
            lines = res.lines;
            if strcmp(res.origin, 'table')
                head = {'', app.t('logic.dnf'), app.t('logic.min')};
                data = [{lines.name}.', {lines.dnf}.', {lines.min}.'];
            else
                if strcmp(res.origin, 'circuit'), g = app.t('logic.fromCircuit'); else, g = app.t('logic.given'); end
                head = {'', g, app.t('logic.dnf'), app.t('logic.min')};
                data = [{lines.name}.', {lines.given}.', {lines.dnf}.', {lines.min}.'];
            end
            dw.ui.richText(obj.UI.equations, struct('header', {head}, 'rows', {data}), 'FontSize', app.fs(13));
            rows = size(tb.in, 1);
            data = cell(rows, numel(tb.inputs) + numel(tb.outputs) + 1);
            for r = 1:rows
                data(r, :) = [arrayfun(@(v) names(v + 1), [tb.in(r, :), tb.out(r, :)], 'UniformOutput', false), {''}];
            end
            obj.UI.table.Data = data;
            obj.UI.table.ColumnName = [tb.inputNames, tb.outputNames, {' '}];
            obj.UI.table.ColumnWidth = [repmat({'1x'}, 1, size(data, 2) - 1), {app.fs(40)}];
            obj.Geo = dw.draw.schematic(obj.UI.ax, res.circuit, 'Accent', app.Config.accent, 'LineWidth', 1.1 * app.Scale);
            obj.renderRun();
        end

        function tick(obj)
            try
                if obj.K >= obj.steps() - 1
                    obj.stop();
                else
                    obj.go(obj.K + 1);
                end
            catch
                obj.stop();         % the window was closed or rebuilt
            end
        end

        function updatePlay(obj)
            if ~isfield(obj.UI, 'play') || ~isvalid(obj.UI.play), return, end
            if isempty(obj.Timer)
                obj.UI.play.Text = ['▶ ' obj.App.t('logic.play')];
            else
                obj.UI.play.Text = ['⏸ ' obj.App.t('logic.pause')];
            end
        end

        function renderRun(obj)
            if isempty(obj.Result) || isempty(obj.Sim) || ~isfield(obj.UI, 'row') || ~isvalid(obj.UI.row), return, end
            app = obj.App;
            names = app.LevelNames;
            tb = obj.Result.table;
            k = obj.K;
            row = obj.Sequence(k + 1);
            n = numel(tb.inputs);
            now = bitget(row, n:-1:1);
            outNow = tb.out(row + 1, :);
            % table: current row, rows already shown, ⚡ where an output changed
            removeStyle(obj.UI.table);
            done = unique(obj.Sequence(1:k)) + 1;
            done(done == row + 1) = [];
            if ~isempty(done)
                addStyle(obj.UI.table, uistyle('BackgroundColor', [0.98 0.95 0.97]), 'row', done);
            end
            addStyle(obj.UI.table, uistyle('BackgroundColor', [0.96 0.86 0.92], 'FontWeight', 'bold'), 'row', row + 1);
            if n + numel(tb.outputs) > 0
                addStyle(obj.UI.table, uistyle('FontColor', app.Config.accent, 'FontWeight', 'bold'), 'column', n + (1:numel(tb.outputs)));
            end
            data = obj.UI.table.Data;
            data(:, end) = {''};
            parts = {app.t('logic.rowText', k + 1, obj.steps(), ...
                strjoin(arrayfun(@(i) sprintf('%s = %s', tb.inputNames{i}, names(now(i) + 1)), 1:n, 'UniformOutput', false), ', '), ...
                strjoin(arrayfun(@(j) sprintf('%s = %s', tb.outputNames{j}, names(outNow(j) + 1)), 1:numel(outNow), 'UniformOutput', false), ', '))};
            mark = '◀';
            if k > 0
                prev = obj.Sequence(k);
                before = bitget(prev, n:-1:1);
                outPrev = tb.out(prev + 1, :);
                parts{end + 1} = app.t('logic.changedIn', strjoin(tb.inputNames(before ~= now), ', '));
                changed = find(outPrev ~= outNow);
                if isempty(changed)
                    parts{end + 1} = app.t('logic.unchangedOut');
                else
                    parts{end + 1} = app.t('logic.changedOut', strjoin(arrayfun(@(j) sprintf('%s: %s → %s', tb.outputNames{j}, ...
                        names(outPrev(j) + 1), names(outNow(j) + 1)), changed, 'UniformOutput', false), ', '));
                    mark = '◀ ⚡';
                end
            end
            data{row + 1, end} = mark;
            obj.UI.table.Data = data;
            scroll(obj.UI.table, 'row', row + 1);
            obj.UI.row.Text = strjoin(parts, '');
            % schematic levels and the growing diagram
            if ~isempty(obj.Geo)
                dw.draw.updateLevels(obj.Geo, obj.Net, obj.Sim.matrix(k + 1, :), obj.Sim.counters(k + 1, :), names);
            end
            traces = obj.Sim.traces;
            for i = 1:numel(traces)
                traces(i).values = traces(i).values(1:k + 1);
                traces(i).hatch = traces(i).hatch(1:k + 1);
            end
            obj.Diagram.setState(traces, k + 1, [0 obj.steps()], k);
            obj.updatePlay();
        end
    end
end
