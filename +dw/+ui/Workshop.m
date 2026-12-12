classdef Workshop < handle
    %WORKSHOP Tab "Schaltungs-Werkstatt": function block diagram editor and simulation.
    %   Everything works by single clicks: choose a block in the palette and
    %   click a grid cell; click an output pin and then an input pin to
    %   connect them; select, then "move" and click the new place.

    properties (SetAccess = private)
        App
        Sim
        Circuit
        Selected = ''           % element id or 'wire:<n>'
        Tool = 'select'
        Armed = ''              % pin waiting for its counterpart
        MoveArmed = false
        Mode = 'edit'           % 'edit' | 'sim'
        Context = []            % exercise that is being worked on (struct with .ex) or []
        Messages = {}
        LastCheck = []
    end

    properties (Constant)
        Extent = [-2.5 -1.5 45.5 23.5]
        MaxBlocks = 60
    end

    properties (Access = private)
        UI = struct()
        Geo = []
        UndoStack = {}
        RedoStack = {}
        Snapshot = []
    end

    methods
        function obj = Workshop(app)
            obj.App = app;
            obj.Sim = dw.ui.LiveSim(app);
            obj.Sim.ChangedFcn = @() obj.simChanged();
            obj.Circuit = dw.ui.Workshop.emptyCircuit();
        end

        function delete(obj)
            delete(obj.Sim);
        end

        function detach(obj)
            if strcmp(obj.Mode, 'sim') && ~isempty(obj.Sim.Circuit)
                obj.Snapshot = obj.Sim.snapshot();
            else
                obj.Snapshot = [];
            end
            obj.Sim.detach();
            obj.UI = struct();
        end

        function build(obj, parent)
            app = obj.App;
            f = @(n) app.fs(n);
            grid = uigridlayout(parent, [4 2], 'RowHeight', {'fit', 'fit', '1x', 0}, 'ColumnWidth', {'1x', f(270)}, ...
                'Padding', [6 6 6 6], 'RowSpacing', 4);
            obj.UI.grid = grid;

            % exercise banner
            banner = uigridlayout(grid, [1 4], 'ColumnWidth', {'1x', 'fit', 'fit', 'fit'}, 'Padding', [6 3 6 3], ...
                'BackgroundColor', [0.96 0.90 0.94]);
            banner.Layout.Column = [1 2];
            obj.UI.banner = banner;
            obj.UI.bannerText = uilabel(banner, 'Text', '', 'FontSize', f(13), 'FontWeight', 'bold', 'WordWrap', 'on');
            obj.UI.bannerResult = uilabel(banner, 'Text', '', 'FontSize', f(13), 'FontWeight', 'bold');
            uibutton(banner, 'Text', app.t('exercise.check'), 'FontSize', f(13), 'FontWeight', 'bold', ...
                'ButtonPushedFcn', @(~, ~) obj.checkExercise());
            uibutton(banner, 'Text', app.t('exercise.back'), 'FontSize', f(13), ...
                'ButtonPushedFcn', @(~, ~) obj.leaveExercise());

            % tool bar
            bar = uigridlayout(grid, [2 12], 'Padding', [0 0 0 0], 'ColumnSpacing', 4, 'RowSpacing', 4, ...
                'ColumnWidth', repmat({'fit'}, 1, 12), 'RowHeight', {'fit', 'fit'});
            bar.Layout.Column = [1 2];
            obj.UI.bar = bar;
            tools = {'select', 'and', 'or', 'not', 'rs', 'counter_up', 'counter_down', 'input', 'output', 'probe'};
            obj.UI.tools = gobjects(1, numel(tools));
            obj.UI.toolNames = tools;
            for i = 1:numel(tools)
                if any(strcmp(tools{i}, {'select', 'input', 'output', 'probe'}))
                    label = app.t(['workshop.tool_' tools{i}]);
                else
                    label = dw.ui.Workshop.symbolLabel(tools{i}, app);
                end
                obj.UI.tools(i) = uibutton(bar, 'state', 'Text', label, 'FontSize', f(12), ...
                    'Tooltip', app.t(['workshop.tip_' tools{i}]), 'ValueChangedFcn', @(~, ~) obj.setTool(tools{i}));
                obj.UI.tools(i).Layout.Row = 1;
                obj.UI.tools(i).Layout.Column = i;
            end
            obj.UI.modeButton = uibutton(bar, 'state', 'Text', app.t('workshop.simulate'), 'FontSize', f(13), ...
                'FontWeight', 'bold', 'Tooltip', app.t('workshop.simulateTip'), ...
                'ValueChangedFcn', @(src, ~) obj.setMode(dw.ui.Workshop.pick(src.Value, 'sim', 'edit')));
            obj.UI.modeButton.Layout.Row = 1;
            obj.UI.modeButton.Layout.Column = 12;
            actions = {'move', @() obj.armMove(); 'delete', @() obj.deleteSelected(); 'undo', @() obj.undo(); ...
                'redo', @() obj.redo(); 'check', @() obj.check(); 'truthTable', @() obj.showTruthTable(); 'toLogic', @() obj.toLogic(); ...
                'new', @() obj.newCircuit(); 'load', @() obj.loadDialog(); 'save', @() obj.saveDialog()};
            obj.UI.actions = struct();
            for i = 1:size(actions, 1)
                fn = actions{i, 2};
                h = uibutton(bar, 'Text', app.t(['workshop.' actions{i, 1}]), 'FontSize', f(12), ...
                    'ButtonPushedFcn', @(~, ~) fn());
                h.Layout.Row = 2;
                h.Layout.Column = i;
                obj.UI.actions.(actions{i, 1}) = h;
            end
            examples = dir(fullfile(dw.root(), 'shared', 'examples', '*.json'));
            items = [{app.t('workshop.examples')}, {examples.name}];
            obj.UI.examples = uidropdown(bar, 'Items', items, 'FontSize', f(12), ...
                'ValueChangedFcn', @(src, ~) obj.loadExample(src));
            obj.UI.examples.Layout.Row = 2;
            obj.UI.examples.Layout.Column = [11 12];

            % canvas and side panel
            obj.UI.ax = uiaxes(grid);
            obj.UI.ax.Toolbar.Visible = 'off';
            disableDefaultInteractivity(obj.UI.ax);
            obj.UI.ax.PickableParts = 'all';
            obj.UI.ax.ButtonDownFcn = @(~, ~) obj.canvasClicked(obj.UI.ax.CurrentPoint(1, 1:2));
            side = uigridlayout(grid, [4 1], 'RowHeight', {'fit', 'fit', 'fit', '1x'}, 'Padding', [0 0 0 0], 'RowSpacing', 4);
            obj.UI.hint = uilabel(side, 'Text', '', 'FontSize', f(12), 'WordWrap', 'on', 'FontColor', [0.1 0.3 0.6]);
            obj.UI.paramPanel = uipanel(side, 'Title', app.t('workshop.properties'), 'FontSize', f(12), 'FontWeight', 'bold');
            obj.UI.params = uigridlayout(obj.UI.paramPanel, [1 2], 'Padding', [6 6 6 6]);
            obj.UI.messages = uitextarea(side, 'Editable', 'off', 'FontSize', f(12), 'Value', dw.ui.Workshop.lines(obj.Messages));
            obj.UI.table = uitable(side, 'FontSize', f(12), 'RowName', {}, 'Visible', 'off');

            simPanel = uipanel(grid, 'Title', app.t('diagram.title'), 'FontSize', f(12), 'FontWeight', 'bold');
            simPanel.Layout.Row = 4;
            simPanel.Layout.Column = [1 2];
            obj.UI.simPanel = simPanel;
            obj.Sim.build(simPanel);
            if ~isempty(obj.Snapshot)
                obj.Sim.restore(obj.Snapshot);
            end
            obj.applyMode();
            obj.redraw();
        end

        function resize(obj)
            if isfield(obj.UI, 'ax') && isvalid(obj.UI.ax)
                obj.redraw();
                obj.Sim.resize();
            end
        end

        % ----- circuit handling -------------------------------------------------

        function loadCircuit(obj, circuit, context)
            %LOADCIRCUIT Replace the circuit. context: [] or struct('ex', exercise, 'kind', 'build'|'fault'|'demo').
            if nargin < 3
                context = [];
            end
            obj.Context = context;
            obj.Circuit = dw.io.normalizeCircuit(circuit);
            obj.UndoStack = {};
            obj.RedoStack = {};
            obj.Selected = '';
            obj.Armed = '';
            obj.Messages = {};
            obj.LastCheck = [];
            obj.Mode = 'edit';
            obj.Tool = 'select';
            obj.applyMode();
            obj.redraw();
        end

        function newCircuit(obj)
            if ~isempty(obj.Context)
                obj.loadCircuit(dw.ui.Workshop.scaffold(obj.Context.ex), obj.Context);
            else
                obj.loadCircuit(dw.ui.Workshop.emptyCircuit());
                obj.autosave();
            end
        end

        function loadFile(obj, file)
            obj.loadCircuit(dw.io.loadCircuit(file));
            obj.autosave();
        end

        function saveFile(obj, file)
            dw.io.saveCircuit(obj.Circuit, file);
        end

        function restoreAutosave(obj)
            file = fullfile(obj.App.dataFolder(), 'DigitalWerkstatt-autosave.json');
            if isfile(file)
                try
                    obj.loadCircuit(dw.io.loadCircuit(file));
                catch
                    % a damaged autosave file is ignored
                end
            end
        end

        function commit(obj, circuit)
            %COMMIT Apply an edit: undo history, autosave, redraw.
            obj.UndoStack{end + 1} = obj.Circuit;
            if numel(obj.UndoStack) > 100
                obj.UndoStack(1) = [];
            end
            obj.RedoStack = {};
            obj.Circuit = circuit;
            obj.autosave();
            obj.redraw();
        end

        function undo(obj)
            if ~isempty(obj.UndoStack) && strcmp(obj.Mode, 'edit')
                obj.RedoStack{end + 1} = obj.Circuit;
                obj.Circuit = obj.UndoStack{end};
                obj.UndoStack(end) = [];
                obj.Selected = '';
                obj.autosave();
                obj.redraw();
            end
        end

        function redo(obj)
            if ~isempty(obj.RedoStack) && strcmp(obj.Mode, 'edit')
                obj.UndoStack{end + 1} = obj.Circuit;
                obj.Circuit = obj.RedoStack{end};
                obj.RedoStack(end) = [];
                obj.Selected = '';
                obj.autosave();
                obj.redraw();
            end
        end

        function setTool(obj, tool)
            obj.Tool = tool;
            obj.MoveArmed = false;
            obj.Armed = '';
            obj.updateToolButtons();
            obj.redraw();
        end

        function armMove(obj)
            if ~isempty(obj.Selected) && ~startsWith(obj.Selected, 'wire:') && strcmp(obj.Mode, 'edit')
                obj.MoveArmed = true;
                obj.setHint(obj.App.t('workshop.hintMove'));
            end
        end

        function setMode(obj, mode)
            if strcmp(mode, 'sim')
                try
                    obj.Sim.setCircuit(obj.Circuit);
                catch err
                    obj.Messages = {err.message};
                    mode = 'edit';
                end
            else
                obj.Sim.pause();
            end
            obj.Mode = mode;
            obj.Selected = '';
            obj.Armed = '';
            obj.MoveArmed = false;
            obj.applyMode();
            obj.redraw();
            drawnow
            obj.Sim.resize();
        end

        function canvasClicked(obj, point)
            %CANVASCLICKED A click on the canvas at grid position point = [x y].
            hit = obj.hitTest(point);
            if strcmp(obj.Mode, 'sim')
                if strcmp(hit.kind, 'element') && startsWith(hit.id, 'I')
                    i = find(cellfun(@(s) strcmp(s.id, hit.id), obj.Circuit.inputs), 1);
                    type = obj.Circuit.inputs{i}.type;
                    if strcmp(type, 'switch')
                        obj.Sim.toggleInput(i);
                    elseif startsWith(type, 'pushbutton')
                        obj.Sim.pressInput(i);
                    end
                end
                return
            end
            c = obj.Circuit;
            if obj.MoveArmed
                obj.MoveArmed = false;
                obj.moveSelected(round(point));
                return
            end
            if strcmp(obj.Tool, 'probe')
                source = '';
                if strcmp(hit.kind, 'outpin')
                    source = hit.name;
                elseif strcmp(hit.kind, 'wire')
                    source = c.wires{hit.index}.from;
                end
                if ~isempty(source)
                    id = dw.ui.Workshop.freeId(c.probes, 'M', 16);
                    c.probes{end + 1} = struct('id', id, 'name', id, 'source', source);
                    obj.Selected = id;
                    obj.commit(c);
                end
                return
            end
            switch hit.kind
                case 'outpin'
                    if ~isempty(obj.Armed) && isKey(obj.Geo.pinIn, obj.Armed)
                        obj.connect(hit.name, obj.Armed);
                    else
                        obj.Armed = hit.name;
                        obj.setHint(obj.App.t('workshop.hintWire'));
                        obj.redraw();
                    end
                case 'inpin'
                    if ~isempty(obj.Armed) && isKey(obj.Geo.pinOut, obj.Armed)
                        obj.connect(obj.Armed, hit.name);
                    else
                        obj.Armed = hit.name;
                        obj.setHint(obj.App.t('workshop.hintWireBack'));
                        obj.redraw();
                    end
                case 'element'
                    obj.Selected = hit.id;
                    obj.Armed = '';
                    obj.redraw();
                case 'wire'
                    obj.Selected = sprintf('wire:%d', hit.index);
                    obj.Armed = '';
                    obj.redraw();
                otherwise
                    if any(strcmp(obj.Tool, {'select', 'probe'}))
                        obj.Selected = '';
                        obj.Armed = '';
                        obj.redraw();
                    else
                        obj.place(obj.Tool, round(point));
                    end
            end
        end

        function place(obj, type, pos)
            %PLACE Put a new block, input or output with its reference point at pos = [x y].
            c = obj.Circuit;
            app = obj.App;
            switch type
                case 'input'
                    if ~isempty(obj.Context) && ~strcmp(obj.Context.kind, 'demo')
                        obj.setHint(app.t('workshop.fixedTerminals'));
                        return
                    end
                    id = dw.ui.Workshop.freeId(c.inputs, 'I', 8);
                    if isempty(id), obj.setHint(app.t('workshop.limitInputs')); return, end
                    item = struct('id', id, 'name', id, 'type', 'switch', 'x', pos(1), 'y', pos(2));
                    c.inputs{end + 1} = item;
                case 'output'
                    if ~isempty(obj.Context) && ~strcmp(obj.Context.kind, 'demo')
                        obj.setHint(app.t('workshop.fixedTerminals'));
                        return
                    end
                    id = dw.ui.Workshop.freeId(c.outputs, 'Q', 8);
                    if isempty(id), obj.setHint(app.t('workshop.limitOutputs')); return, end
                    item = struct('id', id, 'name', id, 'x', pos(1), 'y', pos(2));
                    c.outputs{end + 1} = item;
                otherwise
                    if numel(c.blocks) >= obj.MaxBlocks
                        obj.setHint(app.t('workshop.limitBlocks', obj.MaxBlocks));
                        return
                    end
                    id = dw.ui.Workshop.freeId(c.blocks, 'B', 99);
                    item = struct('id', id, 'type', type, 'x', pos(1), 'y', pos(2));
                    c.blocks{end + 1} = item;
            end
            if ~obj.fits(c, id)
                obj.setHint(app.t('workshop.noRoom'));
                return
            end
            obj.Selected = id;
            obj.commit(c);
        end

        function connect(obj, from, to)
            %CONNECT Wire from an output pin to an input pin (an input pin has one wire at most).
            c = obj.Circuit;
            keep = cellfun(@(w) ~strcmp(w.to, to), c.wires);
            c.wires = c.wires(keep);
            c.wires{end + 1} = struct('from', from, 'to', to);
            obj.Armed = '';
            obj.setHint('');
            obj.commit(c);
        end

        function deleteSelected(obj)
            if isempty(obj.Selected) || ~strcmp(obj.Mode, 'edit')
                return
            end
            c = obj.Circuit;
            id = obj.Selected;
            if startsWith(id, 'wire:')
                c.wires(sscanf(id, 'wire:%d')) = [];
            else
                if ~isempty(obj.Context) && ~strcmp(obj.Context.kind, 'demo') && any(id(1) == 'IQ')
                    obj.setHint(obj.App.t('workshop.fixedTerminals'));
                    return
                end
                lists = {'inputs', 'outputs', 'blocks', 'probes'};
                for i = 1:numel(lists)
                    keep = cellfun(@(s) ~strcmp(s.id, id), c.(lists{i}));
                    c.(lists{i}) = c.(lists{i})(keep);
                end
                touches = @(name) strcmp(name, id) || startsWith(name, [id '.']);
                c.wires = c.wires(cellfun(@(w) ~touches(w.from) && ~touches(w.to), c.wires));
                c.probes = c.probes(cellfun(@(p) ~touches(p.source), c.probes));
            end
            obj.Selected = '';
            obj.commit(c);
        end

        function updateItem(obj, item)
            %UPDATEITEM Store changed parameters of the selected element.
            c = obj.Circuit;
            lists = {'inputs', 'outputs', 'blocks', 'probes'};
            for i = 1:numel(lists)
                k = find(cellfun(@(s) strcmp(s.id, item.id), c.(lists{i})), 1);
                if ~isempty(k)
                    if strcmp(lists{i}, 'blocks')
                        if isfield(item, 'bits') && isfield(item, 'modulo') && ~isempty(item.modulo)
                            item.modulo = min(item.modulo, 2 ^ item.bits);
                        end
                        if isfield(item, 'inputs') && isfield(item, 'negated')
                            item.negated = item.negated(item.negated <= item.inputs);
                        end
                    end
                    c.(lists{i}){k} = item;
                end
            end
            % wires to pins that no longer exist are removed
            c = dw.ui.Workshop.dropDeadWires(c);
            obj.commit(c);
        end

        function messages = check(obj)
            %CHECK Plain-language hints about the circuit (open inputs, unused blocks, ...).
            app = obj.App;
            c = obj.Circuit;
            messages = {};
            try
                net = dw.sim.compile(c);
            catch err
                messages = {err.message};
                obj.showMessages(messages);
                return
            end
            for i = 1:numel(net.open)
                if contains(net.open{i}, '.')
                    messages{end + 1} = app.t('workshop.msgOpenInput', net.open{i}); %#ok<AGROW>
                else
                    messages{end + 1} = app.t('workshop.msgOpenOutput', net.open{i}); %#ok<AGROW>
                end
            end
            used = cellfun(@(w) w.from, c.wires, 'UniformOutput', false);
            used = [used, cellfun(@(p) p.source, c.probes, 'UniformOutput', false)];
            for b = 1:numel(c.blocks)
                id = c.blocks{b}.id;
                if ~any(strcmp(used, id) | startsWith(used, [id '.']))
                    messages{end + 1} = app.t('workshop.msgUnusedBlock', id); %#ok<AGROW>
                end
            end
            for i = 1:numel(c.inputs)
                if ~any(strcmp(used, c.inputs{i}.id))
                    messages{end + 1} = app.t('workshop.msgUnusedInput', c.inputs{i}.id); %#ok<AGROW>
                end
            end
            if ~isempty(obj.Geo) && any(obj.Geo.failed)
                messages{end + 1} = app.t('workshop.msgUnrouted');
            end
            result = dw.sim.simulate(c, struct(), 2);
            if any(result.unstable)
                messages{end + 1} = app.t('diagram.unstable');
            end
            if isempty(messages)
                messages = {app.t('workshop.msgOk')};
            end
            obj.showMessages(messages);
        end

        function ok = toLogic(obj)
            %TOLOGIC Run through the truth table of the circuit in the tab "Schaltfunktion".
            ok = obj.App.Logic.showCircuit(obj.Circuit);
            if ok
                obj.App.selectTab('logic');
            else
                obj.App.alert(obj.App.t('workshop.msgNoTable'));
            end
        end

        function tt = showTruthTable(obj)
            %SHOWTRUTHTABLE Automatic truth table for combinational circuits with up to 6 inputs.
            tt = dw.exercise.truthTable(obj.Circuit);
            if ~tt.valid
                obj.showMessages({obj.App.t('workshop.msgNoTable')});
                return
            end
            names = obj.App.LevelNames;
            if isfield(obj.UI, 'table') && isvalid(obj.UI.table)
                obj.UI.table.Data = arrayfun(@(v) names(v + 1), [tt.in, tt.out], 'UniformOutput', false);
                obj.UI.table.ColumnName = [tt.inputNames, tt.outputNames];
                obj.UI.table.ColumnWidth = repmat({'1x'}, 1, size(tt.in, 2) + size(tt.out, 2));
                obj.UI.table.Visible = 'on';
                obj.UI.messages.Visible = 'off';
                obj.UI.table.Layout.Row = 4;
            end
        end

        function res = checkExercise(obj)
            %CHECKEXERCISE Compare the circuit with the model circuit of the exercise.
            res = [];
            if isempty(obj.Context)
                return
            end
            app = obj.App;
            ex = obj.Context.ex;
            res = dw.exercise.checkCircuit(ex, obj.Circuit);
            obj.LastCheck = res;
            if res.passed
                text = app.t('exercise.correct', res.points, res.maxPoints);
                messages = {text};
            else
                text = app.t('exercise.points', res.points, res.maxPoints);
                messages = {text};
                if ~isempty(res.error)
                    messages{end + 1} = app.t('exercise.cannotSimulate');
                end
                for i = 1:numel(res.locked)
                    messages{end + 1} = app.t('exercise.lockedParam', res.locked{i}); %#ok<AGROW>
                end
                names = cellfun(@(s) s.name, ex.circuit.inputs, 'UniformOutput', false);
                outNames = containers.Map(cellfun(@(s) s.id, ex.circuit.outputs, 'UniformOutput', false), ...
                    cellfun(@(s) s.name, ex.circuit.outputs, 'UniformOutput', false));
                for i = 1:min(4, numel(res.mismatch))
                    m = res.mismatch(i);
                    if res.combinational
                        pairs = cellfun(@(n, v) sprintf('%s = %s', n, v), names, cellstr(m.inputs(:)).', 'UniformOutput', false);
                        messages{end + 1} = app.t('exercise.mismatchCombination', strjoin(pairs, ', '), ...
                            outNames(m.output), m.expected, m.got); %#ok<AGROW>
                    else
                        messages{end + 1} = app.t('exercise.mismatchStep', m.step, outNames(m.output), m.expected, m.got); %#ok<AGROW>
                    end
                end
                if ~isempty(res.unstable)
                    messages{end + 1} = app.t('diagram.unstable');
                end
            end
            if isfield(obj.UI, 'bannerResult') && isvalid(obj.UI.bannerResult)
                obj.UI.bannerResult.Text = text;
            end
            obj.showMessages(messages);
            obj.App.Exercises.reportResult(ex.id, res.points, res.maxPoints);
        end

        function leaveExercise(obj)
            obj.Context = [];
            obj.applyMode();
            obj.App.selectTab('exercises');
        end

        function result = currentResult(obj)
            %CURRENTRESULT Simulation result for export: the live history, else the stored stimulus.
            if strcmp(obj.Mode, 'sim') && obj.Sim.Steps > 0
                result = dw.sim.simulate(obj.Circuit, obj.Sim.stimulus(), obj.Sim.Steps);
            else
                result = dw.sim.simulate(obj.Circuit);
            end
        end

        function circuit = circuitWithStimulus(obj)
            circuit = obj.Circuit;
            if strcmp(obj.Mode, 'sim') && obj.Sim.Steps > 0
                circuit.stimulus = obj.Sim.stimulus();
            end
        end
    end

    methods (Access = private)
        function applyMode(obj)
            if ~isfield(obj.UI, 'grid') || ~isvalid(obj.UI.grid)
                return
            end
            sim = strcmp(obj.Mode, 'sim');
            heights = {'fit', 'fit', '1x', 0};
            if isempty(obj.Context)
                heights{1} = 0;
            else
                ex = obj.Context.ex;
                obj.UI.bannerText.Text = sprintf('%s – %s', obj.App.t('pdf.exercise', ex.id), obj.App.T.pick(ex.title));
            end
            if sim
                heights{4} = '1.1x';
            end
            obj.UI.grid.RowHeight = heights;
            obj.UI.banner.Visible = matlab.lang.OnOffSwitchState(~isempty(obj.Context));
            obj.UI.simPanel.Visible = matlab.lang.OnOffSwitchState(sim);
            obj.UI.modeButton.Value = sim;
            if sim
                obj.UI.modeButton.Text = obj.App.t('workshop.edit');
            else
                obj.UI.modeButton.Text = obj.App.t('workshop.simulate');
            end
            set(obj.UI.tools, 'Enable', matlab.lang.OnOffSwitchState(~sim));
            names = fieldnames(obj.UI.actions);
            for i = 1:numel(names)
                keepOn = any(strcmp(names{i}, {'check', 'truthTable', 'save'}));
                obj.UI.actions.(names{i}).Enable = matlab.lang.OnOffSwitchState(~sim || keepOn);
            end
            % palette of an exercise
            if ~isempty(obj.Context) && ~isempty(obj.Context.ex.task.blocks)
                allowed = [obj.Context.ex.task.blocks, {'select', 'probe'}];
                for i = 1:numel(obj.UI.tools)
                    if ~any(strcmp(obj.UI.toolNames{i}, allowed))
                        obj.UI.tools(i).Enable = 'off';
                    end
                end
            end
            obj.updateToolButtons();
        end

        function updateToolButtons(obj)
            if ~isfield(obj.UI, 'tools')
                return
            end
            for i = 1:numel(obj.UI.tools)
                if isvalid(obj.UI.tools(i))
                    obj.UI.tools(i).Value = strcmp(obj.UI.toolNames{i}, obj.Tool);
                end
            end
        end

        function redraw(obj)
            if ~isfield(obj.UI, 'ax') || ~isvalid(obj.UI.ax)
                obj.Geo = dw.draw.layout(obj.Circuit);
                return
            end
            edit = strcmp(obj.Mode, 'edit');
            obj.Geo = dw.draw.schematic(obj.UI.ax, obj.Circuit, 'Extent', obj.Extent, 'Grid', edit, ...
                'Selected', obj.Selected, 'Armed', obj.Armed, 'Open', true, 'Accent', obj.App.Config.accent, ...
                'LineWidth', 1.0 * obj.App.Scale);
            obj.updateParams();
            if ~edit
                obj.simChanged();
            end
            if isempty(obj.Circuit.inputs) && isempty(obj.Circuit.blocks) && isempty(obj.Circuit.outputs)
                obj.setHint(obj.App.t('workshop.hintEmpty'));
            elseif ~obj.MoveArmed && isempty(obj.Armed)
                obj.setHint(obj.App.t(['workshop.hint_' dw.ui.Workshop.pick(edit, 'edit', 'sim')]));
            end
            obj.UI.messages.Value = dw.ui.Workshop.lines(obj.Messages);
        end

        function simChanged(obj)
            if ~strcmp(obj.Mode, 'sim') || isempty(obj.Geo) || ~isfield(obj.Geo, 'handles') || isempty(obj.Sim.Result)
                return
            end
            k = obj.Sim.displayStep();
            if k < 0 || ~isfield(obj.UI, 'ax') || ~isvalid(obj.UI.ax)
                return
            end
            dw.draw.updateLevels(obj.Geo, obj.Sim.Net, obj.Sim.signalsAt(k), obj.Sim.Result.counters(k + 1, :), ...
                obj.App.LevelNames);
        end

        function updateParams(obj)
            grid = obj.UI.params;
            id = obj.Selected;
            c = obj.Circuit;
            lists = {'inputs', 'input'; 'outputs', 'output'; 'blocks', 'block'; 'probes', 'probe'};
            found = false;
            if ~isempty(id) && ~startsWith(id, 'wire:') && strcmp(obj.Mode, 'edit')
                for i = 1:size(lists, 1)
                    k = find(cellfun(@(s) strcmp(s.id, id), c.(lists{i, 1})), 1);
                    if ~isempty(k)
                        locked = ~isempty(obj.Context) && ~strcmp(obj.Context.kind, 'demo');
                        dw.ui.paramControls(obj.App, grid, lists{i, 2}, c.(lists{i, 1}){k}, @(item) obj.updateItem(item), locked);
                        found = true;
                    end
                end
            end
            if ~found
                delete(grid.Children);
                grid.RowHeight = {'fit'};
                grid.ColumnWidth = {'1x'};
                uilabel(grid, 'Text', obj.App.t('workshop.nothingSelected'), 'FontSize', obj.App.fs(12), 'WordWrap', 'on');
            end
        end

        function showMessages(obj, messages)
            obj.Messages = messages;
            if isfield(obj.UI, 'messages') && isvalid(obj.UI.messages)
                obj.UI.messages.Value = dw.ui.Workshop.lines(messages);
                obj.UI.messages.Visible = 'on';
                obj.UI.table.Visible = 'off';
            end
        end

        function setHint(obj, text)
            if isfield(obj.UI, 'hint') && isvalid(obj.UI.hint)
                obj.UI.hint.Text = text;
            end
        end

        function hit = hitTest(obj, p)
            hit = struct('kind', 'none', 'id', '', 'name', '', 'index', 0);
            geo = obj.Geo;
            blockIds = {geo.blocks.id};
            best = 0.45;
            maps = {geo.pinOut, 'outpin'; geo.pinIn, 'inpin'};
            for m = 1:2
                names = keys(maps{m, 1});
                for i = 1:numel(names)
                    if any(strcmp(blockIds, names{i}))
                        continue            % short form "B1" of the first output
                    end
                    d = norm(maps{m, 1}(names{i}) - p);
                    if d < best
                        best = d;
                        hit.kind = maps{m, 2};
                        hit.name = names{i};
                    end
                end
            end
            if ~strcmp(hit.kind, 'none')
                return
            end
            rects = dw.ui.Workshop.bodies(geo);
            for i = 1:size(rects, 1)
                r = rects{i, 2};
                if p(1) >= r(1) && p(1) <= r(3) && p(2) >= r(2) && p(2) <= r(4)
                    hit.kind = 'element';
                    hit.id = rects{i, 1};
                    return
                end
            end
            probes = geo.circuit.probes;
            for i = 1:numel(probes)
                if isKey(geo.pinOut, probes{i}.source)
                    pos = geo.pinOut(probes{i}.source) + [0.6 0.62];
                    if abs(p(1) - pos(1)) < 0.9 && abs(p(2) - pos(2)) < 0.35
                        hit.kind = 'element';
                        hit.id = probes{i}.id;
                        return
                    end
                end
            end
            for w = 1:numel(geo.wires)
                path = geo.wires{w};
                for i = 1:size(path, 1) - 1
                    a = path(i, :);
                    b = path(i + 1, :);
                    t = max(0, min(1, dot(p - a, b - a) / max(dot(b - a, b - a), eps)));
                    if norm(p - (a + t * (b - a))) < 0.3
                        hit.kind = 'wire';
                        hit.index = w;
                        return
                    end
                end
            end
        end

        function moveSelected(obj, pos)
            c = obj.Circuit;
            id = obj.Selected;
            lists = {'inputs', 'outputs', 'blocks'};
            for i = 1:numel(lists)
                k = find(cellfun(@(s) strcmp(s.id, id), c.(lists{i})), 1);
                if ~isempty(k)
                    c.(lists{i}){k}.x = pos(1);
                    c.(lists{i}){k}.y = pos(2);
                end
            end
            if obj.fits(c, id)
                obj.commit(c);
            else
                obj.setHint(obj.App.t('workshop.noRoom'));
            end
        end

        function ok = fits(obj, circuit, id)
            %FITS True if element id lies on the canvas and overlaps no other element.
            geo = dw.draw.layout(dw.ui.Workshop.withoutWires(circuit));
            rects = dw.ui.Workshop.bodies(geo);
            k = find(strcmp(rects(:, 1), id), 1);
            r = rects{k, 2} + [-0.5 -0.5 0.5 0.5];
            e = obj.Extent;
            ok = r(1) >= e(1) && r(2) >= e(2) && r(3) <= e(3) && r(4) <= e(4);
            for i = 1:size(rects, 1)
                q = rects{i, 2};
                if i ~= k && r(1) < q(3) && r(3) > q(1) && r(2) < q(4) && r(4) > q(2)
                    ok = false;
                end
            end
        end

        function autosave(obj)
            if ~isempty(obj.Context)
                return
            end
            try
                dw.io.saveCircuit(obj.Circuit, fullfile(obj.App.dataFolder(), 'DigitalWerkstatt-autosave.json'));
            catch
                % autosave is a convenience; editing goes on without it
            end
        end

        function loadDialog(obj)
            [name, folder] = uigetfile({'*.json', 'JSON'}, obj.App.t('workshop.load'));
            figure(obj.App.Fig);
            if ischar(name)
                try
                    obj.loadFile(fullfile(folder, name));
                catch err
                    obj.App.alert(err.message);
                end
            end
        end

        function saveDialog(obj)
            [name, folder] = uiputfile({'*.json', 'JSON'}, obj.App.t('workshop.save'), 'schaltung.json');
            figure(obj.App.Fig);
            if ischar(name)
                obj.saveFile(fullfile(folder, name));
                obj.showMessages({obj.App.t('pdf.savedTo', fullfile(folder, name)), obj.App.t('pdf.onlineHint')});
            end
        end

        function loadExample(obj, src)
            if src.ValueIndex > 1
                obj.loadFile(fullfile(dw.root(), 'shared', 'examples', src.Value));
            end
            src.ValueIndex = 1;
        end
    end

    methods (Static)
        function c = emptyCircuit()
            c = dw.io.normalizeCircuit(struct('format', 'digital-werkstatt/1'));
        end

        function c = scaffold(ex)
            %SCAFFOLD Starting circuit of a build task: only the given inputs and outputs (or the faulty circuit).
            if ~isempty(ex.task.faulty)
                c = ex.task.faulty;
            else
                c = ex.circuit;
                c.blocks = {};
                c.wires = {};
                c.probes = {};
            end
            c.stimulus = struct();
        end

        function c = withoutWires(c)
            c.wires = {};
        end

        function c = dropDeadWires(c)
            geo = dw.draw.layout(dw.ui.Workshop.withoutWires(c));
            keep = cellfun(@(w) isKey(geo.pinOut, w.from) && isKey(geo.pinIn, w.to), c.wires);
            c.wires = c.wires(keep);
            c.probes = c.probes(cellfun(@(p) isKey(geo.pinOut, p.source), c.probes));
        end

        function rects = bodies(geo)
            %BODIES Bounding boxes {id, [x1 y1 x2 y2]} of all elements.
            rects = cell(0, 2);
            for i = 1:numel(geo.inputs)
                e = geo.inputs(i);
                rects(end + 1, :) = {e.id, [e.x - 1.2, e.y - 0.5, e.x + e.w - 0.2, e.y + 0.5]}; %#ok<AGROW>
            end
            for i = 1:numel(geo.outputs)
                e = geo.outputs(i);
                rects(end + 1, :) = {e.id, [e.x + 0.2, e.y - 0.5, e.x + e.w + 1.2, e.y + 0.5]}; %#ok<AGROW>
            end
            for i = 1:numel(geo.blocks)
                e = geo.blocks(i);
                rects(end + 1, :) = {e.id, [e.x, e.y - 0.6, e.x + e.w, e.y + e.h]}; %#ok<AGROW>
            end
        end

        function id = freeId(items, prefix, maximum)
            used = cellfun(@(s) s.id, items, 'UniformOutput', false);
            id = '';
            for n = 1:maximum
                candidate = sprintf('%s%d', prefix, n);
                if ~any(strcmp(used, candidate))
                    id = candidate;
                    return
                end
            end
        end

        function label = symbolLabel(type, app)
            switch type
                case 'and', label = '&';
                case 'or', label = '≥1';
                case 'not', label = '1 ○';
                case 'rs', label = 'RS';
                case 'counter_up', label = 'CTR +';
                case 'counter_down', label = 'CTR −';
                otherwise, label = app.t(['block.' type]);
            end
        end

        function list = lines(list)
            %LINES Column cell array for a text area (never empty).
            list = list(:);
            if isempty(list)
                list = {''};
            end
        end

        function value = pick(condition, a, b)
            if condition
                value = a;
            else
                value = b;
            end
        end
    end
end
