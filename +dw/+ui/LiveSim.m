classdef LiveSim < handle
    %LIVESIM Live simulation panel: input controls, lamps, mode buttons and the timing diagram.
    %   Modes: 'step' (every input change is a new time step), 'run' (time
    %   runs by a timer that pauses itself), 'plan' (input patterns are
    %   drawn by clicking, outputs are recomputed for the whole time axis).

    properties (SetAccess = private)
        App
        Circuit = []
        Net = []
        State = []
        Levels = false(1, 0)        % levels for the next step
        Patterns = {}               % input history, one char row per input
        Steps = 0
        Result = []
        Mode = 'step'
        AutoStep = true
        Running = false
        Period = 0.5
        Window = 16
        ViewStart = 0
        Cursor = NaN
        BusFormat = 'dec'
        Diagram = []
        Ax = []
    end

    properties
        ChangedFcn = []             % called after every change of the simulation
        LabelMode = 'both'
    end

    properties (Access = private)
        Timer = []
        LastInput = uint64(0)
        Pulse = false(1, 0)         % push-buttons that are pressed for the next step only
        UI = struct()
    end

    methods
        function obj = LiveSim(app)
            obj.App = app;
        end

        function delete(obj)
            obj.stopTimer();
        end

        function setCircuit(obj, circuit)
            obj.pause();
            obj.Circuit = dw.io.normalizeCircuit(circuit);
            obj.Net = dw.sim.compile(obj.Circuit);
            obj.Mode = 'step';
            obj.reset();
            obj.buildControls();
        end

        function reset(obj)
            %RESET Clear the diagram and settle once at k = 0.
            if isempty(obj.Net)
                return
            end
            obj.pause();
            n = obj.Net.nIn;
            obj.Patterns = repmat({''}, 1, n);
            obj.Pulse = false(1, n);
            obj.Levels = false(1, n);
            for i = 1:n
                obj.Levels(i) = dw.sim.inputLevel(obj.Net.inputs{i}, '', 0);
            end
            obj.Steps = 0;
            obj.ViewStart = 0;
            obj.Cursor = NaN;
            if strcmp(obj.Mode, 'plan')
                obj.startPlan(16);
            else
                obj.advance();
            end
        end

        function snap = snapshot(obj)
            snap = struct('circuit', obj.Circuit, 'patterns', {obj.Patterns}, 'mode', obj.Mode, ...
                'levels', obj.Levels, 'window', obj.Window);
        end

        function restore(obj, snap)
            if isempty(snap) || isempty(snap.circuit)
                return
            end
            obj.Circuit = snap.circuit;
            obj.Net = dw.sim.compile(obj.Circuit);
            obj.Patterns = snap.patterns;
            obj.Mode = snap.mode;
            if strcmp(obj.Mode, 'run'), obj.Mode = 'step'; end
            obj.Window = snap.window;
            obj.Pulse = false(1, obj.Net.nIn);
            obj.recompute();
            obj.Levels = snap.levels;
            obj.buildControls();
        end

        function build(obj, parent)
            %BUILD Create the components inside parent (a grid cell or panel).
            app = obj.App;
            f = @(n) app.fs(n);
            grid = uigridlayout(parent, [3 1], 'RowHeight', {'fit', 'fit', '1x'}, 'Padding', [4 4 4 4], 'RowSpacing', 4);
            obj.UI.controls = uigridlayout(grid, [1 1], 'Padding', [0 0 0 0]);
            bar = uigridlayout(grid, [1 17], 'Padding', [0 0 0 0], 'ColumnSpacing', 4, ...
                'ColumnWidth', {'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', '1x', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit'});
            obj.UI.mode = uidropdown(bar, 'Items', {app.t('sim.modeStep'), app.t('sim.modeRun'), app.t('sim.modePlan')}, ...
                'ItemsData', {'step', 'run', 'plan'}, 'Value', obj.Mode, 'FontSize', f(12), ...
                'Tooltip', app.t('sim.mode'), 'ValueChangedFcn', @(src, ~) obj.setMode(src.Value));
            obj.UI.step = uibutton(bar, 'Text', app.t('sim.step'), 'FontSize', f(12), 'FontWeight', 'bold', ...
                'ButtonPushedFcn', @(~, ~) obj.stepClicked());
            obj.UI.auto = uicheckbox(bar, 'Text', app.t('sim.autoStep'), 'Value', obj.AutoStep, 'FontSize', f(12), ...
                'Tooltip', app.t('sim.autoStepTip'), 'ValueChangedFcn', @(src, ~) obj.setAutoStep(src.Value));
            obj.UI.run = uibutton(bar, 'Text', app.t('sim.start'), 'FontSize', f(12), ...
                'ButtonPushedFcn', @(~, ~) obj.toggleRun());
            obj.UI.period = uidropdown(bar, 'Items', {'0,2 s', '0,5 s', '1 s', '2 s'}, 'ItemsData', [0.2 0.5 1 2], ...
                'Value', obj.Period, 'FontSize', f(12), 'Tooltip', app.t('sim.period'), ...
                'ValueChangedFcn', @(src, ~) obj.setPeriod(src.Value));
            obj.UI.less = uibutton(bar, 'Text', app.t('sim.fewerSteps'), 'FontSize', f(12), ...
                'ButtonPushedFcn', @(~, ~) obj.changePlanLength(-8));
            obj.UI.more = uibutton(bar, 'Text', app.t('sim.moreSteps'), 'FontSize', f(12), ...
                'ButtonPushedFcn', @(~, ~) obj.changePlanLength(8));
            uibutton(bar, 'Text', app.t('sim.clear'), 'FontSize', f(12), 'Tooltip', app.t('sim.clearTip'), ...
                'ButtonPushedFcn', @(~, ~) obj.reset());
            obj.UI.status = uilabel(bar, 'Text', '', 'FontSize', f(11), 'FontColor', [0.7 0.1 0.1]);
            uibutton(bar, 'Text', '◀', 'FontSize', f(12), 'Tooltip', app.t('sim.scrollLeft'), ...
                'ButtonPushedFcn', @(~, ~) obj.scroll(-1));
            uibutton(bar, 'Text', '▶', 'FontSize', f(12), 'Tooltip', app.t('sim.scrollRight'), ...
                'ButtonPushedFcn', @(~, ~) obj.scroll(1));
            uibutton(bar, 'Text', '−', 'FontSize', f(12), 'Tooltip', app.t('sim.zoomOut'), ...
                'ButtonPushedFcn', @(~, ~) obj.zoom(2));
            uibutton(bar, 'Text', '+', 'FontSize', f(12), 'Tooltip', app.t('sim.zoomIn'), ...
                'ButtonPushedFcn', @(~, ~) obj.zoom(0.5));
            uibutton(bar, 'Text', app.t('sim.showAll'), 'FontSize', f(12), ...
                'ButtonPushedFcn', @(~, ~) obj.showAll());
            uibutton(bar, 'Text', app.t('sim.cursorOff'), 'FontSize', f(12), 'Tooltip', app.t('sim.cursorTip'), ...
                'ButtonPushedFcn', @(~, ~) obj.setCursor(NaN));
            obj.UI.bus = uidropdown(bar, 'Items', {app.t('sim.busDec'), app.t('sim.busBin'), app.t('sim.busHex')}, 'ItemsData', {'dec', 'bin', 'hex'}, ...
                'Value', obj.BusFormat, 'FontSize', f(12), 'Tooltip', app.t('sim.busFormat'), ...
                'ValueChangedFcn', @(src, ~) obj.setBusFormat(src.Value));
            obj.UI.stepLabel = uilabel(bar, 'Text', '', 'FontSize', f(11));

            obj.Ax = uiaxes(grid);
            obj.Diagram = dw.ui.TimingDiagram(obj.Ax, 'Style', app.diagramStyle(), 'LevelNames', app.LevelNames, ...
                'LabelMode', obj.LabelMode, 'BusFormat', obj.BusFormat, 'StepLabel', app.t('diagram.step'));
            obj.Diagram.ClickedFcn = @(k, trace, upper) obj.diagramClicked(k, trace);
            obj.UI.valid = true;
            obj.buildControls();
            obj.updateButtons();
        end

        function detach(obj)
            %DETACH Forget the components (they are about to be deleted).
            obj.pause();
            obj.UI = struct();
            obj.Diagram = [];
            obj.Ax = [];
        end

        function resize(obj)
            if ~isempty(obj.Diagram) && isvalid(obj.Ax)
                obj.Diagram.refresh();
            end
        end

        % ----- actions (also used by the tests) -------------------------------

        function toggleInput(obj, i)
            %TOGGLEINPUT Flip a switch; in step mode with auto-step this is a new time step.
            obj.touch();
            obj.Levels(i) = ~obj.Levels(i);
            if strcmp(obj.Mode, 'step') && obj.AutoStep
                obj.advance();
            else
                obj.updateControls();
            end
        end

        function pressInput(obj, i)
            %PRESSINPUT Push-button: a pulse of exactly one step.
            obj.touch();
            rest = dw.sim.inputLevel(obj.Net.inputs{i}, '', 0);
            obj.Levels(i) = ~rest;
            obj.Pulse(i) = true;
            if strcmp(obj.Mode, 'step') && obj.AutoStep
                obj.advance();      % the pulse
                obj.advance();      % back to rest, so the whole pulse is visible
            else
                obj.updateControls();
            end
        end

        function stepClicked(obj)
            obj.touch();
            if strcmp(obj.Mode, 'plan')
                return
            end
            obj.advance();
        end

        function setMode(obj, mode)
            obj.pause();
            previous = obj.Mode;
            obj.Mode = mode;
            if strcmp(mode, 'plan') && ~strcmp(previous, 'plan')
                obj.startPlan(max(16, obj.Steps));
            elseif ~strcmp(mode, 'plan') && strcmp(previous, 'plan')
                for i = 1:obj.Net.nIn
                    obj.Levels(i) = dw.sim.inputLevel(obj.Net.inputs{i}, obj.Patterns{i}, obj.Steps);
                end
            end
            obj.updateButtons();
            obj.render();
        end

        function setAutoStep(obj, on)
            obj.AutoStep = on;
        end

        function setPeriod(obj, seconds)
            obj.Period = seconds;
            if obj.Running
                obj.pause();
                obj.toggleRun();
            end
        end

        function toggleRun(obj)
            if obj.Running
                obj.pause();
                return
            end
            if ~strcmp(obj.Mode, 'run')
                obj.setMode('run');
            end
            obj.touch();
            obj.Running = true;
            obj.Timer = timer('ExecutionMode', 'fixedSpacing', 'Period', obj.Period, 'StartDelay', obj.Period, ...
                'TimerFcn', @(~, ~) obj.tick(), 'Name', 'DigitalWerkstattRun');
            start(obj.Timer);
            obj.updateButtons();
        end

        function pause(obj)
            obj.stopTimer();
            obj.Running = false;
            obj.updateButtons();
        end

        function tick(obj)
            %TICK One step of the run mode; pauses after 2 minutes without any input.
            if ~isvalid(obj) || ~obj.Running
                return
            end
            if toc(obj.LastInput) > 120
                obj.pause();
                obj.setStatus(obj.App.t('sim.autoPaused'));
                return
            end
            try
                obj.advance();
            catch
                obj.pause();
            end
        end

        function changePlanLength(obj, delta)
            if strcmp(obj.Mode, 'plan')
                obj.startPlan(min(512, max(8, obj.Steps + delta)));
            end
        end

        function togglePlanCell(obj, i, k)
            %TOGGLEPLANCELL Plan mode: flip the level of input i at step k.
            if k < 0 || k >= obj.Steps
                return
            end
            pattern = obj.Patterns{i};
            pattern(k + 1) = char('0' + (pattern(k + 1) == '0'));
            obj.Patterns{i} = pattern;
            obj.recompute();
            obj.render();
        end

        function scroll(obj, direction)
            obj.ViewStart = max(0, obj.ViewStart + direction * max(1, round(obj.Window / 2)));
            obj.render(false);
        end

        function zoom(obj, factor)
            obj.Window = min(512, max(8, round(obj.Window * factor)));
            obj.ViewStart = max(0, obj.Steps - obj.Window);
            obj.render(false);
        end

        function showAll(obj)
            obj.Window = min(512, max(8, obj.Steps));
            obj.ViewStart = max(0, obj.Steps - obj.Window);
            obj.render(false);
        end

        function setCursor(obj, k)
            obj.Cursor = k;
            obj.render(false);
            obj.notifyChanged();
        end

        function setBusFormat(obj, format)
            obj.BusFormat = format;
            if ~isempty(obj.Diagram)
                obj.Diagram.BusFormat = format;
                obj.Diagram.refresh();
            end
        end

        function k = displayStep(obj)
            %DISPLAYSTEP Step whose values are shown (cursor, else the latest step).
            if ~isnan(obj.Cursor) && obj.Cursor < obj.Steps
                k = obj.Cursor;
            else
                k = obj.Steps - 1;
            end
        end

        function sig = signalsAt(obj, k)
            sig = obj.Result.matrix(k + 1, :);
        end

        function str = signal(obj, id)
            %SIGNAL Values of an input, output or block pin so far as a string of '0'/'1'.
            str = '';
            if isempty(obj.Result) || obj.Steps == 0
                return
            end
            j = find(cellfun(@(s) strcmp(s.id, id), obj.Circuit.outputs), 1);
            if ~isempty(j)
                src = obj.Net.outSrc(j);
            else
                src = obj.Net.index(id);
            end
            if src == 0
                str = repmat('0', 1, obj.Steps);
            else
                str = char('0' + obj.Result.matrix(1:obj.Steps, src).');
            end
        end

        function stim = stimulus(obj)
            stim = struct();
            for i = 1:obj.Net.nIn
                stim.(obj.Net.inputs{i}.id) = obj.Patterns{i};
            end
        end
    end

    methods (Access = private)
        function touch(obj)
            obj.LastInput = tic;
        end

        function advance(obj)
            %ADVANCE Append one step with the current input levels.
            n = obj.Net.nIn;
            k = obj.Steps;
            for i = 1:n
                type = obj.Net.inputs{i}.type;
                if any(strcmp(type, {'clock', 'const'}))
                    obj.Levels(i) = dw.sim.inputLevel(obj.Net.inputs{i}, '', k);
                end
                obj.Patterns{i}(k + 1) = char('0' + obj.Levels(i));
            end
            [obj.State, rec] = dw.sim.step(obj.Net, obj.State0(), obj.Levels);
            obj.appendRecord(rec);
            % released push-buttons return to rest for the following step
            for i = find(obj.Pulse)
                obj.Levels(i) = dw.sim.inputLevel(obj.Net.inputs{i}, '', 0);
            end
            obj.Pulse(:) = false;
            if obj.Steps > obj.ViewStart + obj.Window
                obj.ViewStart = obj.Steps - obj.Window;
            end
            obj.render();
        end

        function state = State0(obj)
            if obj.Steps == 0
                state = dw.sim.reset(obj.Net);
            else
                state = obj.State;
            end
        end

        function appendRecord(obj, rec)
            r = obj.Result;
            if obj.Steps == 0 || isempty(r)
                r = struct('matrix', false(64, obj.Net.nSig), 'unstable', false(1, 64), ...
                    'unstableSig', false(64, obj.Net.nSig), 'forbidden', false(64, obj.Net.nB), ...
                    'counters', nan(64, obj.Net.nB));
            end
            k = obj.Steps + 1;
            if k > size(r.matrix, 1)
                grow = size(r.matrix, 1);
                r.matrix(end + grow, 1) = false;
                r.unstable(end + grow) = false;
                r.unstableSig(end + grow, 1) = false;
                r.forbidden(end + grow, 1) = false;
                r.counters = [r.counters; nan(grow, obj.Net.nB)];
            end
            r.matrix(k, :) = rec.sig;
            r.unstable(k) = rec.unstable;
            r.unstableSig(k, :) = rec.unstableSig;
            r.forbidden(k, :) = rec.forbidden;
            r.counters(k, :) = rec.count;
            obj.Result = r;
            obj.Steps = k;
        end

        function recompute(obj)
            %RECOMPUTE Simulate the whole history again from the input patterns.
            n = max([cellfun(@numel, obj.Patterns), 1]);
            res = dw.sim.simulate(obj.Circuit, obj.stimulus(), n);
            obj.Result = struct('matrix', res.matrix, 'unstable', res.unstable, 'unstableSig', res.unstableSig, ...
                'forbidden', res.forbidden, 'counters', res.counters);
            obj.State = res.state;
            obj.Steps = n;
        end

        function startPlan(obj, n)
            for i = 1:obj.Net.nIn
                pattern = obj.Patterns{i};
                for k = numel(pattern):n - 1
                    pattern(k + 1) = char('0' + dw.sim.inputLevel(obj.Net.inputs{i}, pattern, k));
                end
                obj.Patterns{i} = pattern(1:n);
            end
            obj.recompute();
            obj.Window = min(512, max(8, n));
            obj.ViewStart = 0;
            obj.render();
        end

        function diagramClicked(obj, k, trace)
            obj.touch();
            if strcmp(obj.Mode, 'plan') && trace >= 1 && trace <= obj.Net.nIn
                type = obj.Net.inputs{trace}.type;
                if ~any(strcmp(type, {'clock', 'const'}))
                    obj.togglePlanCell(trace, k);
                    return
                end
            end
            if k < obj.Steps
                obj.setCursor(k);
            end
        end

        function render(obj, notify)
            if nargin < 2
                notify = true;
            end
            if ~isempty(obj.Diagram) && ~isempty(obj.Result) && isvalid(obj.Ax)
                n = obj.Steps;
                r = obj.Result;
                traces = dw.sim.buildTraces(obj.Net, r.matrix(1:n, :), r.unstableSig(1:n, :), ...
                    r.forbidden(1:n, :), r.counters(1:n, :));
                d = obj.Diagram;
                d.LevelNames = obj.App.LevelNames;
                d.LabelMode = obj.LabelMode;
                cursor = obj.Cursor;
                if cursor >= n, cursor = NaN; end
                d.setState(traces, n, [obj.ViewStart, obj.ViewStart + obj.Window], cursor);
                obj.updateControls();
                k = obj.displayStep();
                message = '';
                if k >= 0
                    if r.unstable(k + 1)
                        message = obj.App.t('diagram.unstable');
                    elseif any(r.forbidden(k + 1, :))
                        message = obj.App.t('diagram.forbidden');
                    end
                end
                obj.setStatus(message);
                obj.UI.stepLabel.Text = sprintf('%s = %d', obj.App.t('diagram.step'), k);
            end
            if notify
                obj.notifyChanged();
            end
        end

        function notifyChanged(obj)
            if ~isempty(obj.ChangedFcn)
                obj.ChangedFcn();
            end
        end

        function setStatus(obj, message)
            if isfield(obj.UI, 'status') && isvalid(obj.UI.status)
                obj.UI.status.Text = message;
            end
        end

        function stopTimer(obj)
            if ~isempty(obj.Timer) && isvalid(obj.Timer)
                stop(obj.Timer);
                delete(obj.Timer);
            end
            obj.Timer = [];
        end

        function updateButtons(obj)
            if ~isfield(obj.UI, 'mode') || ~isvalid(obj.UI.mode)
                return
            end
            onOff = @(tf) matlab.lang.OnOffSwitchState(tf);
            plan = strcmp(obj.Mode, 'plan');
            obj.UI.mode.Value = obj.Mode;
            obj.UI.step.Enable = onOff(~plan && ~obj.Running);
            obj.UI.auto.Enable = onOff(strcmp(obj.Mode, 'step'));
            obj.UI.run.Enable = onOff(~plan);
            obj.UI.period.Enable = onOff(~plan);
            obj.UI.less.Enable = onOff(plan);
            obj.UI.more.Enable = onOff(plan);
            if obj.Running
                obj.UI.run.Text = obj.App.t('sim.pause');
            else
                obj.UI.run.Text = obj.App.t('sim.start');
            end
        end

        function buildControls(obj)
            %BUILDCONTROLS Switches, push-buttons and lamps for the current circuit.
            if ~isfield(obj.UI, 'controls') || ~isvalid(obj.UI.controls) || isempty(obj.Net)
                return
            end
            app = obj.App;
            delete(obj.UI.controls.Children);
            nIn = obj.Net.nIn;
            nOut = numel(obj.Circuit.outputs);
            grid = uigridlayout(obj.UI.controls, [1, nIn + nOut + 3], 'Padding', [0 0 0 0], 'ColumnSpacing', 6, ...
                'ColumnWidth', [{'fit'}, repmat({'fit'}, 1, nIn), {'1x', 'fit'}, repmat({'fit'}, 1, nOut)], ...
                'Scrollable', 'on');
            uilabel(grid, 'Text', [app.t('group.input') ':'], 'FontSize', app.fs(12), 'FontWeight', 'bold');
            obj.UI.inputs = cell(1, nIn);     % a cell, not a graphics array: the kinds differ (state button, button, label)
            obj.UI.inputTypes = cellfun(@(x) x.type, obj.Net.inputs, 'UniformOutput', false);
            for i = 1:nIn
                in = obj.Net.inputs{i};
                switch in.type
                    case 'switch'
                        obj.UI.inputs{i} = uibutton(grid, 'state', 'FontSize', app.fs(13), ...
                            'Tooltip', app.t('inputType.switch'), 'ValueChangedFcn', @(~, ~) obj.toggleInput(i));
                    case {'pushbutton_no', 'pushbutton_nc'}
                        obj.UI.inputs{i} = uibutton(grid, 'FontSize', app.fs(13), ...
                            'Tooltip', app.t(['inputType.' in.type]), 'ButtonPushedFcn', @(~, ~) obj.pressInput(i));
                    otherwise
                        obj.UI.inputs{i} = uilabel(grid, 'FontSize', app.fs(13), 'Tooltip', app.t(['inputType.' in.type]));
                end
            end
            uilabel(grid, 'Text', '');
            uilabel(grid, 'Text', [app.t('group.output') ':'], 'FontSize', app.fs(12), 'FontWeight', 'bold');
            obj.UI.lamps = gobjects(1, nOut);
            obj.UI.lampLabels = gobjects(1, nOut);
            for j = 1:nOut
                lampCell = uigridlayout(grid, [1 2], 'ColumnWidth', {app.fs(20), 'fit'}, 'Padding', [0 0 0 0], 'ColumnSpacing', 3);
                obj.UI.lamps(j) = uilamp(lampCell);
                obj.UI.lampLabels(j) = uilabel(lampCell, 'FontSize', app.fs(13));
            end
            obj.updateControls();
        end

        function updateControls(obj)
            if ~isfield(obj.UI, 'inputs') || isempty(obj.Net) || numel(obj.UI.inputs) ~= obj.Net.nIn ...
                    || numel(obj.UI.lamps) ~= numel(obj.Circuit.outputs) || ~iscell(obj.UI.inputs) || ~all(cellfun(@isvalid, obj.UI.inputs)) ...
                    || ~all(isvalid(obj.UI.lamps))
                return          % controls of another circuit; buildControls follows
            end
            types = cellfun(@(x) x.type, obj.Net.inputs, 'UniformOutput', false);
            if ~isfield(obj.UI, 'inputTypes') || ~isequal(obj.UI.inputTypes, types)
                obj.buildControls();     % an input changed its kind (switch, push-button, clock)
                return
            end
            names = obj.App.LevelNames;
            for i = 1:obj.Net.nIn
                in = obj.Net.inputs{i};
                level = obj.Levels(i);
                h = obj.UI.inputs{i};
                switch in.type
                    case 'switch'
                        h.Text = sprintf('%s: %s', in.name, names(level + 1));
                        if isprop(h, 'Value'), h.Value = level; end
                    case {'pushbutton_no', 'pushbutton_nc'}
                        h.Text = sprintf('%s ⏷ (%s)', in.name, names(level + 1));
                    case 'clock'
                        h.Text = sprintf('%s ⎍', in.name);
                    otherwise
                        h.Text = sprintf('%s = %s', in.name, names(level + 1));
                end
            end
            k = obj.displayStep();
            for j = 1:numel(obj.Circuit.outputs)
                level = false;
                src = obj.Net.outSrc(j);
                if k >= 0 && src > 0 && ~isempty(obj.Result)
                    level = obj.Result.matrix(k + 1, src);
                end
                if level
                    obj.UI.lamps(j).Color = [1 0.8 0.1];
                else
                    obj.UI.lamps(j).Color = [0.75 0.75 0.75];
                end
                obj.UI.lampLabels(j).Text = sprintf('%s: %s', obj.Circuit.outputs{j}.name, names(level + 1));
            end
        end
    end
end
