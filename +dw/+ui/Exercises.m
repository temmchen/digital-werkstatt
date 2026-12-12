classdef Exercises < handle
    %EXERCISES Tab "Übungen": catalogue by level, task text, hints, automatic check.
    %   The solution always comes from the simulator. Nothing about the student is stored.

    properties (SetAccess = private)
        App
        Items
        Current = []            % loaded exercise
        Solution = []           % simulation result of the model circuit
        Answer = struct()       % drawn traces and counter values
        TableAnswer = []
        HintsShown = 0
        Checked = []            % result of the last trace check
        TableChecked = []
        FindText = ''           % equations written for a task "find"
        FindChecked = []        % result of the last equation check
        Results                 % containers.Map id -> [points maxPoints] (this session only)
        SelectedCell = [0 NaN]  % [trace index, step] of the counter cell being edited
    end

    properties (Access = private)
        UI = struct()
        Diagram = []
        Level = 1
    end

    methods
        function obj = Exercises(app)
            obj.App = app;
            obj.Items = dw.exercise.list();
            obj.Results = containers.Map('KeyType', 'char', 'ValueType', 'any');
        end

        function detach(obj)
            obj.UI = struct();
            obj.Diagram = [];
        end

        function build(obj, parent)
            app = obj.App;
            f = @(n) app.fs(n);
            grid = uigridlayout(parent, [1 2], 'ColumnWidth', {f(300), '1x'}, 'Padding', [6 6 6 6]);
            left = uigridlayout(grid, [2 1], 'RowHeight', {'fit', '1x'}, 'Padding', [0 0 0 0]);
            levels = unique([obj.Items.level]);
            obj.UI.level = uidropdown(left, 'Items', arrayfun(@(l) app.t(sprintf('exercise.level%d', l)), levels, 'UniformOutput', false), ...
                'ItemsData', levels, 'Value', obj.Level, 'FontSize', f(13), ...
                'ValueChangedFcn', @(src, ~) obj.setLevel(src.Value));
            obj.UI.list = uilistbox(left, 'FontSize', f(13), 'ValueChangedFcn', @(src, ~) obj.select(src.Value));

            right = uigridlayout(grid, [5 1], 'RowHeight', {'fit', f(86), 'fit', 'fit', '1x'}, 'Padding', [0 0 0 0], 'RowSpacing', 5);
            obj.UI.title = uilabel(right, 'Text', '', 'FontSize', f(16), 'FontWeight', 'bold', 'FontColor', app.Config.accent);
            obj.UI.text = dw.ui.richText(right);     % shows NOT as a bar over the letter
            bar = uigridlayout(right, [1 9], 'ColumnWidth', {'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', '1x'}, ...
                'Padding', [0 0 0 0], 'ColumnSpacing', 5);
            obj.UI.hintButton = uibutton(bar, 'Text', app.t('exercise.hint'), 'FontSize', f(12), 'ButtonPushedFcn', @(~, ~) obj.showHint());
            obj.UI.checkButton = uibutton(bar, 'Text', app.t('exercise.check'), 'FontSize', f(12), 'FontWeight', 'bold', ...
                'ButtonPushedFcn', @(~, ~) obj.check());
            obj.UI.solutionButton = uibutton(bar, 'Text', app.t('exercise.showSolution'), 'FontSize', f(12), ...
                'ButtonPushedFcn', @(~, ~) obj.showSolution());
            obj.UI.resetButton = uibutton(bar, 'Text', app.t('exercise.reset'), 'FontSize', f(12), 'ButtonPushedFcn', @(~, ~) obj.resetAnswer());
            obj.UI.openButton = uibutton(bar, 'Text', app.t('exercise.openWorkshop'), 'FontSize', f(12), 'FontWeight', 'bold', ...
                'ButtonPushedFcn', @(~, ~) obj.openInWorkshop());
            uibutton(bar, 'Text', app.t('exercise.worksheetPdf'), 'FontSize', f(12), 'ButtonPushedFcn', @(~, ~) obj.exportPdf('worksheet'));
            uibutton(bar, 'Text', app.t('exercise.solutionPdf'), 'FontSize', f(12), 'ButtonPushedFcn', @(~, ~) obj.exportPdf('solution'));
            uibutton(bar, 'Text', app.t('exercise.resultPdf'), 'FontSize', f(12), 'ButtonPushedFcn', @(~, ~) obj.exportPdf('result'));
            obj.UI.score = uilabel(bar, 'Text', '', 'FontSize', f(13), 'FontWeight', 'bold', 'HorizontalAlignment', 'right');
            obj.UI.hints = uilabel(right, 'Text', '', 'FontSize', f(12), 'WordWrap', 'on', 'FontColor', [0.1 0.3 0.6]);
            obj.UI.task = uigridlayout(right, [1 1], 'Padding', [0 0 0 0]);
            obj.fillList();
            if isempty(obj.Current) && ~isempty(obj.Items)
                obj.select(obj.Items(1).id);
            else
                obj.render();
            end
        end

        function resize(obj)
            if ~isempty(obj.Diagram) && isvalid(obj.Diagram.Axes)
                obj.Diagram.refresh();
            end
        end

        function setLevel(obj, level)
            obj.Level = level;
            obj.fillList();
            items = obj.Items([obj.Items.level] == level);
            if ~isempty(items)
                obj.select(items(1).id);
            end
        end

        function select(obj, id)
            %SELECT Load an exercise and start with an empty answer.
            obj.Current = dw.exercise.load(id);
            obj.Level = obj.Current.level;
            obj.Solution = dw.sim.simulate(obj.Current.circuit, obj.Current.stimulus);
            obj.HintsShown = 0;
            obj.resetAnswer();
        end

        function resetAnswer(obj)
            ex = obj.Current;
            obj.Answer = struct();
            for i = 1:numel(ex.task.draw)
                obj.Answer.(ex.task.draw{i}) = repmat('?', 1, obj.Solution.steps);
            end
            for i = 1:numel(ex.task.counters)
                obj.Answer.(ex.task.counters{i}) = nan(1, obj.Solution.steps);
            end
            obj.TableAnswer = [];
            if ex.task.table
                tt = dw.exercise.truthTable(ex.circuit);
                obj.TableAnswer = nan(size(tt.out));
            end
            obj.Checked = [];
            obj.TableChecked = [];
            obj.FindText = '';
            obj.FindChecked = [];
            obj.SelectedCell = [0 NaN];
            obj.render();
        end

        function setTraceValue(obj, id, k, value)
            %SETTRACEVALUE Answer for trace id at step k: '0', '1' or '?'; counters: a number or NaN.
            if k < 0 || k >= obj.Solution.steps
                return
            end
            current = obj.Answer.(id);
            if ischar(current)
                current(k + 1) = value;
            else
                current(k + 1) = value;
            end
            obj.Answer.(id) = current;
            obj.Checked = [];
            obj.updateDiagram();
        end

        function setTableValue(obj, row, column, value)
            obj.TableAnswer(row, column) = value;
            obj.TableChecked = [];
        end

        function showHint(obj)
            hints = obj.App.T.pick(obj.Current.hints);
            obj.HintsShown = min(numel(hints), obj.HintsShown + 1);
            obj.renderHints();
        end

        function [points, maxPoints] = check(obj)
            %CHECK Mark wrong steps and rows and show the score.
            ex = obj.Current;
            points = 0;
            maxPoints = 0;
            if ~isempty(ex.task.draw) || ~isempty(ex.task.counters)
                obj.Checked = dw.exercise.checkTraces(ex, obj.Answer);
                points = points + obj.Checked.points;
                maxPoints = maxPoints + obj.Checked.maxPoints;
            end
            if ~isempty(ex.task.find)
                obj.FindChecked = dw.exercise.checkEquation(ex, obj.FindText);
                points = points + obj.FindChecked.points;
                maxPoints = maxPoints + obj.FindChecked.maxPoints;
                obj.renderFind();
            end
            if ex.task.table
                obj.TableChecked = dw.exercise.checkTable(ex, obj.TableAnswer);
                points = points + obj.TableChecked.points;
                maxPoints = maxPoints + obj.TableChecked.maxPoints;
            end
            if maxPoints > 0
                obj.reportResult(ex.id, points, maxPoints);
            end
            obj.updateDiagram();
            obj.updateTable();
            obj.renderScore();
        end

        function showSolution(obj)
            ex = obj.Current;
            ids = {obj.Solution.net.blocks.id};
            for i = 1:numel(ex.task.draw)
                obj.Answer.(ex.task.draw{i}) = dw.sim.signalString(obj.Solution, ex.task.draw{i});
            end
            for i = 1:numel(ex.task.counters)
                obj.Answer.(ex.task.counters{i}) = obj.Solution.counters(:, strcmp(ids, ex.task.counters{i})).';
            end
            if ex.task.table
                tt = dw.exercise.truthTable(ex.circuit);
                obj.TableAnswer = tt.out;
            end
            if ~isempty(ex.task.find)
                obj.setFindText(dw.exercise.findSolutionText(ex, obj.Solution));
            end
            obj.Checked = [];
            obj.TableChecked = [];
            obj.updateDiagram();
            obj.updateTable();
            if isfield(obj.UI, 'score') && isvalid(obj.UI.score)
                obj.UI.score.Text = obj.App.t('exercise.solutionShown');
            end
        end

        function openInWorkshop(obj)
            %OPENINWORKSHOP Build, fault-finding and demo tasks continue in the circuit workshop.
            ex = obj.Current;
            if ex.task.build || ~isempty(ex.task.faulty)
                kind = dw.ui.Workshop.pick(~isempty(ex.task.faulty), 'fault', 'build');
                obj.App.Workshop.loadCircuit(dw.ui.Workshop.scaffold(ex), struct('ex', ex, 'kind', kind));
            else
                circuit = ex.circuit;
                obj.App.Workshop.loadCircuit(circuit, struct('ex', ex, 'kind', 'demo'));
                obj.App.Workshop.setMode('sim');
            end
            obj.App.selectTab('workshop');
        end

        function enterEquation(obj, text)
            %ENTEREQUATION Write the equations of a task "find" (as typed in the field).
            obj.setFindText(text);
        end

        function reportResult(obj, id, points, maxPoints)
            obj.Results(id) = [points maxPoints];
            obj.fillList();
            obj.renderScore();
        end

        function file = exportPdf(obj, kind, file)
            %EXPORTPDF Worksheet, solution or result sheet of the current exercise.
            app = obj.App;
            ex = obj.Current;
            if nargin < 3
                folder = app.ExportView.folder();
                file = fullfile(folder, sprintf('%s_%s_%s.pdf', kind, strrep(ex.id, '.', '-'), char(datetime('today', 'Format', 'yyyy-MM-dd'))));
            end
            meta = app.ExportView.meta();
            args = {'Language', app.T.Language, 'Meta', meta, 'LevelNames', app.LevelNames};
            switch kind
                case 'solution'
                    dw.export.worksheet(ex, file, args{:}, 'Solution', true);
                case 'result'
                    answer = struct('traces', obj.Answer, 'table', obj.TableAnswer, 'find', obj.FindText);
                    if isKey(obj.Results, ex.id)
                        answer.points = obj.Results(ex.id);
                    end
                    dw.export.worksheet(ex, file, args{:}, 'Answer', answer);
                otherwise
                    dw.export.worksheet(ex, file, args{:});
            end
            app.ExportView.report(file);
        end
    end

    methods (Access = private)
        function fillList(obj)
            if ~isfield(obj.UI, 'list') || ~isvalid(obj.UI.list)
                return
            end
            items = obj.Items([obj.Items.level] == obj.Level);
            labels = cell(1, numel(items));
            for i = 1:numel(items)
                mark = '';
                if isKey(obj.Results, items(i).id)
                    r = obj.Results(items(i).id);
                    mark = sprintf('   %d/%d', r(1), r(2));
                    if r(1) == r(2), mark = [mark ' ✓']; end %#ok<AGROW>
                end
                labels{i} = sprintf('%s (%s) %s%s', items(i).id, items(i).type, obj.App.T.pick(items(i).title), mark);
            end
            obj.UI.level.Value = obj.Level;
            obj.UI.list.Items = cellfun(@dw.logic.toUnicode, labels, 'UniformOutput', false);
            obj.UI.list.ItemsData = {items.id};
            if ~isempty(obj.Current) && any(strcmp({items.id}, obj.Current.id))
                obj.UI.list.Value = obj.Current.id;
            end
        end

        function render(obj)
            if ~isfield(obj.UI, 'title') || ~isvalid(obj.UI.title) || isempty(obj.Current)
                return
            end
            app = obj.App;
            ex = obj.Current;
            obj.fillList();
            obj.UI.title.Text = dw.logic.toUnicode(sprintf('%s – %s', app.t('pdf.exercise', ex.id), app.T.pick(ex.title)));
            dw.ui.richText(obj.UI.text, {app.T.pick(ex.text), [app.t('pdf.practice') ': ' app.T.pick(ex.practice)]}, 'FontSize', app.fs(13));
            obj.renderHints();
            isFind = ~isempty(ex.task.find);
            hasTraces = ~isempty(ex.task.draw) || ~isempty(ex.task.counters);
            checkable = hasTraces || ex.task.table || isFind;
            inWorkshop = ex.task.build || ~isempty(ex.task.faulty) || ex.task.free || ~checkable;
            onOff = @(tf) matlab.lang.OnOffSwitchState(tf);
            obj.UI.checkButton.Enable = onOff(checkable);
            obj.UI.solutionButton.Enable = onOff(checkable);
            obj.UI.resetButton.Enable = onOff(checkable);
            obj.UI.openButton.Enable = onOff(inWorkshop);

            delete(obj.UI.task.Children);
            obj.Diagram = [];
            obj.UI.table = [];
            rows = {};
            if checkable && ~isFind && ~(ex.task.build && isempty(ex.task.faulty))
                rows{end + 1} = 'circuit';    % the circuit belongs to the task, as on the worksheet
            end
            if hasTraces || isFind, rows{end + 1} = 'traces'; end
            if isFind, rows{end + 1} = 'find'; end
            if ex.task.table, rows{end + 1} = 'table'; end
            if isempty(rows), rows = {'info'}; end
            heights = repmat({'1x'}, 1, numel(rows));
            heights(strcmp(rows, 'circuit')) = {app.fs(190)};
            heights(strcmp(rows, 'find')) = {app.fs(150)};
            obj.UI.task.RowHeight = heights;
            obj.UI.task.ColumnWidth = {'1x'};
            for r = 1:numel(rows)
                switch rows{r}
                    case 'circuit'
                        axS = uiaxes(obj.UI.task);
                        axS.Toolbar.Visible = 'off';
                        disableDefaultInteractivity(axS);
                        shown = ex.circuit;
                        if ~isempty(ex.task.faulty)
                            shown = ex.task.faulty;
                        end
                        drawnow
                        dw.draw.schematic(axS, shown, 'Accent', dw.config().accent);
                    case 'traces'
                        box = uigridlayout(obj.UI.task, [2 1], 'RowHeight', {'fit', '1x'}, 'Padding', [0 0 0 0], 'RowSpacing', 3);
                        top = uigridlayout(box, [1 4], 'ColumnWidth', {'1x', 'fit', app.fs(90), 'fit'}, 'Padding', [0 0 0 0]);
                        hint = app.t('exercise.drawHint');
                        if isFind, hint = ''; end
                        uilabel(top, 'Text', hint, 'FontSize', app.fs(12), 'WordWrap', 'on');
                        obj.UI.counterLabel = uilabel(top, 'Text', '', 'FontSize', app.fs(12));
                        obj.UI.counterValue = uispinner(top, 'Limits', [0 255], 'Value', 0, 'FontSize', app.fs(12), ...
                            'RoundFractionalValues', 'on', 'Visible', onOff(~isempty(ex.task.counters)));
                        uibutton(top, 'Text', app.t('exercise.enter'), 'FontSize', app.fs(12), ...
                            'Visible', onOff(~isempty(ex.task.counters)), ...
                            'ButtonPushedFcn', @(~, ~) obj.counterEntered(obj.UI.counterValue.Value));
                        ax = uiaxes(box);
                        obj.Diagram = dw.ui.TimingDiagram(ax, 'Style', app.diagramStyle(), 'LevelNames', app.LevelNames, ...
                            'LabelMode', 'name', 'ShowValue', false, 'StepLabel', app.t('diagram.step'), ...
                            'Guides', ex.task.draw);
                        obj.Diagram.ClickedFcn = @(k, trace, upper) obj.diagramClicked(k, trace, upper);
                    case 'find'
                        % the diagram is given completely; the student writes the equation
                        fg = uigridlayout(obj.UI.task, [4 2], 'ColumnWidth', {'1x', 'fit'}, ...
                            'RowHeight', {'fit', app.fs(56), app.fs(28), 'fit'}, 'Padding', [0 0 0 0], 'RowSpacing', 3);
                        lbl = uilabel(fg, 'Text', [app.t('exercise.findLabel') ' – ' app.t('exercise.findHint')], ...
                            'FontSize', app.fs(12), 'WordWrap', 'on');
                        lbl.Layout.Column = [1 2];
                        obj.UI.findText = uitextarea(fg, 'Value', {obj.FindText}, 'FontSize', app.fs(15), 'FontName', dw.ui.barFont(), ...
                            'ValueChangedFcn', @(src, ~) obj.setFindText(strjoin(src.Value, newline)), ...
                            'ValueChangingFcn', @(~, ev) obj.setFindText(strjoin(cellstr(ev.Value), newline), true));
                        opsGrid = uigridlayout(fg, [2 3], 'ColumnWidth', repmat({app.fs(36)}, 1, 3), 'RowHeight', repmat({app.fs(26)}, 1, 2), ...
                            'Padding', [0 0 0 0], 'RowSpacing', 2, 'ColumnSpacing', 2);
                        ops = {'¬', '∧', '∨', '⊕', '(', ')'};
                        opNames = {'not', 'and', 'or', 'xor', 'lpar', 'rpar'};
                        for i = 1:numel(ops)
                            op = ops{i};
                            label = op;
                            if i == 1, label = ['X' char(773)]; end     % NOT is a bar, as in class
                            uibutton(opsGrid, 'Text', label, 'FontSize', app.fs(14), 'FontWeight', 'bold', ...
                                'Tooltip', app.t(['logic.op_' opNames{i}]), 'ButtonPushedFcn', @(~, ~) obj.pressOp(op));
                        end
                        obj.UI.findPreview = dw.ui.richText(fg);
                        obj.UI.findPreview.Layout.Column = [1 2];
                        obj.UI.findMessage = uilabel(fg, 'Text', '', 'FontSize', app.fs(12), 'WordWrap', 'on');
                        obj.UI.findMessage.Layout.Column = [1 2];
                    case 'table'
                        tt = dw.exercise.truthTable(ex.circuit);
                        obj.UI.table = uitable(obj.UI.task, 'FontSize', app.fs(13), 'RowName', {}, ...
                            'ColumnName', [tt.inputNames, tt.outputNames, {' '}], ...
                            'ColumnEditable', [false(1, numel(tt.inputs)), true(1, numel(tt.outputs)), false], ...
                            'ColumnFormat', [repmat({'char'}, 1, numel(tt.inputs)), ...
                            repmat({{' ', app.LevelNames(1), app.LevelNames(2)}}, 1, numel(tt.outputs)), {'char'}], ...
                            'CellEditCallback', @(~, evt) obj.tableEdited(evt));
                    otherwise
                        if ex.task.free
                            key = 'exercise.infoFree';
                        elseif ~isempty(ex.task.faulty)
                            key = 'exercise.infoFault';
                        elseif ex.task.build
                            key = 'exercise.infoBuild';
                        else
                            key = 'exercise.infoDemo';
                        end
                        uilabel(obj.UI.task, 'Text', app.t(key), 'FontSize', app.fs(14), 'WordWrap', 'on', ...
                            'VerticalAlignment', 'top');
                end
            end
            drawnow
            obj.renderFind();
            obj.updateDiagram();
            obj.updateTable();
            obj.renderScore();
        end

        function pressOp(obj, op)
            if strcmp(op, '¬')
                obj.setFindText(dw.logic.toBars(obj.FindText, 'last'));   % bar over the name or bracket at the end
            else
                obj.setFindText([obj.FindText op]);
            end
        end

        function setFindText(obj, text, typing)
            %SETFINDTEXT Equations of a task "find" (typing: only while the field is edited).
            if nargin < 3 || ~typing, text = dw.logic.toBars(text); end   % NOT typed as ¬ ! ~ ' becomes a bar
            obj.FindText = char(text);
            obj.FindChecked = [];
            if (nargin < 3 || ~typing) && isfield(obj.UI, 'findText') && isvalid(obj.UI.findText)
                obj.UI.findText.Value = strsplit(obj.FindText, newline);
            end
            obj.renderFind();
            obj.updateDiagram();
        end

        function renderFind(obj)
            if ~isfield(obj.UI, 'findPreview') || isempty(obj.UI.findPreview) || ~isvalid(obj.UI.findPreview)
                return
            end
            app = obj.App;
            lines = strtrim(strsplit(strrep(dw.logic.fromBars(obj.FindText), ';', newline), newline));
            lines = lines(~cellfun(@isempty, lines));
            if isempty(lines), lines = {''}; end
            dw.ui.richText(obj.UI.findPreview, strjoin(lines, '   ·   '), 'FontSize', app.fs(15), ...
                'Color', app.Config.accent, 'Scroll', false);
            c = obj.FindChecked;
            msg = '';
            color = [0 0 0];
            if ~isempty(c)
                if ~isempty(c.error)
                    msg = app.t(c.error.key, c.error.args{:});
                    color = [0.75 0.1 0.1];
                else
                    key = 'exercise.points';
                    if c.passed, key = 'exercise.correct'; else, color = [0.75 0.1 0.1]; end
                    name = '';
                    for i = 1:numel(obj.Current.circuit.outputs)
                        if strcmp(obj.Current.circuit.outputs{i}.id, obj.Current.task.find{1})
                            name = obj.Current.circuit.outputs{i}.name;
                        end
                    end
                    msg = [app.t(key, c.points, c.maxPoints) ' · ' app.t('exercise.findLegend', name)];
                end
            end
            obj.UI.findMessage.Text = msg;
            obj.UI.findMessage.FontColor = color;
        end

        function renderHints(obj)
            if ~isfield(obj.UI, 'hints') || ~isvalid(obj.UI.hints)
                return
            end
            hints = obj.App.T.pick(obj.Current.hints);
            lines = cell(1, obj.HintsShown);
            for i = 1:obj.HintsShown
                lines{i} = dw.logic.toUnicode(sprintf('%s %d: %s', obj.App.t('exercise.hint'), i, hints{i}));
            end
            if isempty(lines)
                lines = '';
            end
            obj.UI.hints.Text = lines;
            obj.UI.hintButton.Text = sprintf('%s (%d/%d)', obj.App.t('exercise.hint'), obj.HintsShown, numel(hints));
        end

        function renderScore(obj)
            if ~isfield(obj.UI, 'score') || ~isvalid(obj.UI.score) || isempty(obj.Current)
                return
            end
            text = '';
            if isKey(obj.Results, obj.Current.id)
                r = obj.Results(obj.Current.id);
                if r(1) == r(2)
                    text = obj.App.t('exercise.correct', r(1), r(2));
                else
                    text = obj.App.t('exercise.points', r(1), r(2));
                end
            end
            obj.UI.score.Text = text;
        end

        function updateDiagram(obj)
            if isempty(obj.Diagram) || ~isvalid(obj.Diagram.Axes)
                return
            end
            traces = dw.exercise.answerTraces(obj.Current, obj.Solution, obj.Answer);
            wrong = struct();
            if ~isempty(obj.Checked)
                wrong = obj.Checked.wrong;
            end
            if ~isempty(obj.FindChecked)
                % under each given output: the course of the student's equation
                [traces, mine] = dw.exercise.findTraces(traces, obj.FindChecked, @(n) obj.App.t('exercise.findYours', n));
                for f = reshape(fieldnames(mine), 1, [])
                    wrong.(f{1}) = mine.(f{1});
                end
            end
            obj.Diagram.Wrong = wrong;
            cursor = NaN;
            if obj.SelectedCell(1) > 0
                cursor = obj.SelectedCell(2);
            end
            obj.Diagram.setState(traces, obj.Solution.steps, [0 obj.Solution.steps], cursor);
            obj.Diagram.refresh();
        end

        function updateTable(obj)
            if ~isfield(obj.UI, 'table') || isempty(obj.UI.table) || ~isvalid(obj.UI.table)
                return
            end
            names = obj.App.LevelNames;
            tt = dw.exercise.truthTable(obj.Current.circuit);
            rows = size(tt.in, 1);
            data = cell(rows, size(tt.in, 2) + size(tt.out, 2) + 1);
            for r = 1:rows
                for c = 1:size(tt.in, 2)
                    data{r, c} = names(tt.in(r, c) + 1);
                end
                bad = false;
                for c = 1:size(tt.out, 2)
                    v = obj.TableAnswer(r, c);
                    if isnan(v)
                        data{r, size(tt.in, 2) + c} = ' ';
                    else
                        data{r, size(tt.in, 2) + c} = names(v + 1);
                    end
                    bad = bad || (~isempty(obj.TableChecked) && obj.TableChecked.wrong(r, c));
                end
                data{r, end} = dw.ui.Workshop.pick(bad, '✗', dw.ui.Workshop.pick(isempty(obj.TableChecked), '', '✓'));
            end
            tbl = obj.UI.table;
            tbl.Data = data;
            removeStyle(tbl);
            addStyle(tbl, uistyle('HorizontalAlignment', 'center'));
            if ~isempty(obj.TableChecked)
                [r, c] = find(obj.TableChecked.wrong);
                if ~isempty(r)
                    addStyle(tbl, uistyle('BackgroundColor', [1 0.82 0.82], 'FontWeight', 'bold'), 'cell', [r, c + size(tt.in, 2)]);
                end
            end
        end

        function tableEdited(obj, evt)
            tt = dw.exercise.truthTable(obj.Current.circuit);
            column = evt.Indices(2) - numel(tt.inputs);
            value = NaN;
            k = find(obj.App.LevelNames == strtrim(char(evt.NewData)), 1);
            if ~isempty(k)
                value = k - 1;
            end
            obj.setTableValue(evt.Indices(1), column, value);
        end

        function diagramClicked(obj, k, trace, upper)
            traces = obj.Solution.traces;
            if trace < 1 || k >= obj.Solution.steps
                return
            end
            id = traces(trace).id;
            ex = obj.Current;
            if any(strcmp(id, ex.task.draw))
                value = char('0' + upper);
                if obj.Answer.(id)(k + 1) == value
                    value = '?';            % a second click on the same level clears the cell
                end
                obj.SelectedCell = [0 NaN];
                obj.setTraceValue(id, k, value);
            elseif any(strcmp(id, ex.task.counters)) && strcmp(traces(trace).kind, 'bus')
                obj.SelectedCell = [trace k];
                obj.UI.counterLabel.Text = obj.App.t('exercise.counterAt', k);
                obj.UI.counterValue.Limits = [0 2 ^ traces(trace).bits - 1];
                current = obj.Answer.(id)(k + 1);
                if ~isnan(current)
                    obj.UI.counterValue.Value = current;
                end
                obj.updateDiagram();
            end
        end

        function counterEntered(obj, value)
            %COUNTERENTERED Store the counter value for the selected cell and move on to the next one.
            if obj.SelectedCell(1) == 0
                return
            end
            id = obj.Solution.traces(obj.SelectedCell(1)).id;
            k = obj.SelectedCell(2);
            obj.SelectedCell(2) = min(k + 1, obj.Solution.steps - 1);
            obj.UI.counterLabel.Text = obj.App.t('exercise.counterAt', obj.SelectedCell(2));
            obj.setTraceValue(id, k, value);
        end
    end
end
