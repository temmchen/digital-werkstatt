classdef Workbench < handle
    %WORKBENCH Tab "Werkbank": one block with its parameters, symbol, table, function and timing diagram.

    properties (SetAccess = private)
        App
        Sim
        Block = struct('id', 'B1', 'type', 'and', 'inputs', 2, 'negated', [])
        InputTypes = struct()       % pin name -> input type chosen by the user
        Circuit = []
    end

    properties (Access = private)
        UI = struct()
        Geo = []
        Snapshot = []
        TableKind = ''
    end

    methods
        function obj = Workbench(app)
            obj.App = app;
            obj.Sim = dw.ui.LiveSim(app);
            obj.Sim.LabelMode = 'name';
            obj.Sim.ChangedFcn = @() obj.simChanged();
            obj.Circuit = obj.makeCircuit();
        end

        function delete(obj)
            delete(obj.Sim);
        end

        function detach(obj)
            if ~isempty(obj.Sim.Circuit)
                obj.Snapshot = obj.Sim.snapshot();
            end
            obj.Sim.detach();
            obj.UI = struct();
        end

        function build(obj, parent)
            app = obj.App;
            grid = uigridlayout(parent, [2 3], 'RowHeight', {'1x', '1.2x'}, 'ColumnWidth', {app.fs(250), '1x', app.fs(330)}, ...
                'Padding', [6 6 6 6]);
            left = uipanel(grid, 'Title', app.t('workbench.block'), 'FontSize', app.fs(12), 'FontWeight', 'bold');
            lg = uigridlayout(left, [3 1], 'RowHeight', {'fit', 'fit', '1x'}, 'Padding', [6 6 6 6], 'Scrollable', 'on');
            types = fieldnames(dw.sim.registry());
            order = {'and', 'or', 'not', 'rs', 'counter_up', 'counter_down'};
            types = [order(ismember(order, types)), setdiff(types.', order)];
            obj.UI.type = uidropdown(lg, 'Items', cellfun(@(c) app.t(['block.' c]), types, 'UniformOutput', false), ...
                'ItemsData', types, 'Value', obj.Block.type, 'FontSize', app.fs(13), ...
                'ValueChangedFcn', @(src, ~) obj.setType(src.Value));
            obj.UI.params = uigridlayout(lg, [1 2], 'Padding', [0 0 0 0]);
            obj.UI.inputTypes = uigridlayout(lg, [1 2], 'Padding', [0 0 0 0]);

            mid = uipanel(grid, 'Title', app.t('workbench.symbol'), 'FontSize', app.fs(12), 'FontWeight', 'bold');
            mg = uigridlayout(mid, [2 1], 'RowHeight', {'1x', 'fit'}, 'Padding', [4 4 4 4]);
            obj.UI.ax = uiaxes(mg);
            obj.UI.ax.Toolbar.Visible = 'off';
            disableDefaultInteractivity(obj.UI.ax);
            mg.RowHeight = {'1x', app.fs(30)};
            obj.UI.equation = dw.ui.richText(mg);     % NOT as a bar over the letter

            right = uipanel(grid, 'Title', '', 'FontSize', app.fs(12), 'FontWeight', 'bold');
            obj.UI.tablePanel = right;
            rg = uigridlayout(right, [2 1], 'RowHeight', {'1x', 'fit'}, 'Padding', [4 4 4 4]);
            obj.UI.table = uitable(rg, 'FontSize', app.fs(13), 'RowName', {}, 'ColumnEditable', false);
            obj.UI.toLogic = uibutton(rg, 'Text', app.t('logic.runTable'), 'FontSize', app.fs(12), ...
                'ButtonPushedFcn', @(~, ~) obj.toLogic());

            bottom = uipanel(grid, 'Title', app.t('diagram.title'), 'FontSize', app.fs(12), 'FontWeight', 'bold');
            bottom.Layout.Row = 2;
            bottom.Layout.Column = [1 3];
            obj.Sim.build(bottom);
            if ~isempty(obj.Snapshot)
                obj.Sim.restore(obj.Snapshot);
                obj.refreshStatic();
            else
                obj.apply();
            end
        end

        function resize(obj)
            if isfield(obj.UI, 'ax') && isvalid(obj.UI.ax)
                obj.drawSymbol();
                obj.Sim.resize();
            end
        end

        function setType(obj, type)
            obj.Block = struct('id', 'B1', 'type', type);
            obj.InputTypes = struct();
            obj.apply();
        end

        function setBlock(obj, block)
            % a smaller bit width limits modulo and start value
            if isfield(block, 'bits') && isfield(block, 'modulo') && ~isempty(block.modulo)
                block.modulo = min(block.modulo, 2 ^ block.bits);
            end
            if isfield(block, 'inputs') && isfield(block, 'negated')
                block.negated = block.negated(block.negated <= block.inputs);
            end
            obj.Block = block;
            obj.apply();
        end

        function setInputType(obj, pin, type)
            obj.InputTypes.(['p' pin]) = type;
            obj.apply();
        end

        function circuit = makeCircuit(obj)
            %MAKECIRCUIT Circuit with the single block, one input per pin and one lamp per output.
            def = dw.sim.registry().(obj.Block.type);
            p = dw.sim.blockParams(def, obj.Block);
            [inPins, outPins] = def.pins(p);
            block = obj.Block;
            block.x = 7;
            block.y = 1;
            circuit = struct('format', 'digital-werkstatt/1');
            circuit.title = struct('de', '', 'fr', '');
            circuit.inputs = cell(1, numel(inPins));
            circuit.wires = {};
            for i = 1:numel(inPins)
                switch def.category
                    case 'gate'
                        name = char('A' + i - 1);
                        type = 'switch';
                    case 'counter'
                        name = inPins{i};
                        type = 'pushbutton_no';
                    otherwise
                        name = inPins{i};
                        type = 'switch';
                end
                key = ['p' inPins{i}];
                if isfield(obj.InputTypes, key)
                    type = obj.InputTypes.(key);
                end
                circuit.inputs{i} = struct('id', sprintf('I%d', i), 'name', name, 'type', type, 'period', 2, 'high', 1, ...
                    'x', 0, 'y', 1 + i);
                circuit.wires{end + 1} = struct('from', sprintf('I%d', i), 'to', ['B1.' inPins{i}]);
            end
            circuit.outputs = cell(1, numel(outPins));
            for j = 1:numel(outPins)
                name = outPins{j};
                if strcmp(name, 'NQ'), name = dw.logic.barName('Q'); end
                if strcmp(name, 'GE'), name = sprintf('Z≥%d', p.threshold); end
                circuit.outputs{j} = struct('id', sprintf('Q%d', j), 'name', name, 'x', 14, 'y', 1 + j);
                circuit.wires{end + 1} = struct('from', ['B1.' outPins{j}], 'to', sprintf('Q%d', j));
            end
            circuit.blocks = {block};
            circuit.probes = {};
        end
    end

    methods (Access = private)
        function apply(obj)
            obj.Circuit = obj.makeCircuit();
            obj.Sim.setCircuit(obj.Circuit);
            obj.refreshStatic();
        end

        function refreshStatic(obj)
            if ~isfield(obj.UI, 'params') || ~isvalid(obj.UI.params)
                return
            end
            app = obj.App;
            obj.Circuit = obj.Sim.Circuit;
            dw.ui.paramControls(app, obj.UI.params, 'block', obj.Block, @(b) obj.setBlock(b));
            % input types
            g = obj.UI.inputTypes;
            delete(g.Children);
            n = numel(obj.Circuit.inputs);
            g.RowHeight = repmat({'fit'}, 1, n);
            g.ColumnWidth = {'fit', '1x'};
            types = {'switch', 'pushbutton_no', 'pushbutton_nc', 'clock'};
            def = dw.sim.registry().(obj.Block.type);
            [inPins, ~] = def.pins(dw.sim.blockParams(def, obj.Block));
            for i = 1:n
                in = obj.Circuit.inputs{i};
                uilabel(g, 'Text', in.name, 'FontSize', app.fs(12), 'FontWeight', 'bold');
                pin = inPins{i};
                uidropdown(g, 'Items', cellfun(@(c) app.t(['inputType.' c]), types, 'UniformOutput', false), ...
                    'ItemsData', types, 'Value', in.type, 'FontSize', app.fs(12), ...
                    'ValueChangedFcn', @(src, ~) obj.setInputType(pin, src.Value));
            end
            obj.fillTable();
            obj.drawSymbol();
        end

        function drawSymbol(obj)
            ax = obj.UI.ax;
            obj.Geo = dw.draw.schematic(ax, obj.Circuit, 'Accent', obj.App.Config.accent, 'LineWidth', 1.2 * obj.App.Scale);
            obj.simChanged();
        end

        function setEquation(obj, str)
            app = obj.App;
            dw.ui.richText(obj.UI.equation, str, 'FontSize', app.fs(17), 'Bold', true, 'Align', 'center', ...
                'Color', app.Config.accent, 'Scroll', false);
        end

        function toLogic(obj)
            %TOLOGIC Run through the truth table of the block in the tab "Schaltfunktion".
            if obj.App.Logic.showCircuit(obj.Circuit)
                obj.App.selectTab('logic');
            end
        end

        function fillTable(obj)
            app = obj.App;
            def = dw.sim.registry().(obj.Block.type);
            p = dw.sim.blockParams(def, obj.Block);
            names = app.LevelNames;
            tbl = obj.UI.table;
            removeStyle(tbl);
            obj.UI.toLogic.Visible = strcmp(def.category, 'gate');
            switch def.category
                case 'gate'
                    tt = dw.exercise.truthTable(obj.Circuit);
                    data = [arrayfun(@(v) names(v + 1), [tt.in, tt.out], 'UniformOutput', false), ...
                        repmat({''}, size(tt.in, 1), 1)];
                    tbl.ColumnName = [tt.inputNames, tt.outputNames, {' '}];
                    obj.UI.tablePanel.Title = app.t('pdf.truthTable');
                    inNames = tt.inputNames;
                    if isfield(p, 'negated')
                        for i = p.negated
                            inNames{i} = ['¬' inNames{i}];
                        end
                    end
                    obj.setEquation(['Q = ' def.expression(p, inNames)]);
                case 'flipflop'
                    next = {app.t('workbench.keep'), names(1), names(2), ''};
                    switch p.priority
                        case 'reset', next{4} = names(1);
                        case 'set', next{4} = names(2);
                        otherwise, next{4} = app.t('workbench.forbidden');
                    end
                    data = [{names(1); names(1); names(2); names(2)}, {names(1); names(2); names(1); names(2)}, ...
                        next([1 2 3 4]).', repmat({''}, 4, 1)];
                    data(2, 3) = next(2);
                    data(3, 3) = next(3);
                    tbl.ColumnName = {'S', 'R', 'Q', ' '};
                    obj.UI.tablePanel.Title = app.t('workbench.stateTable');
                    switch p.priority
                        case 'reset', obj.setEquation('Q := (S ∨ Q) ∧ ¬R');
                        case 'set', obj.setEquation('Q := S ∨ (Q ∧ ¬R)');
                        otherwise, obj.setEquation(['S = R = 1: ' app.t('workbench.forbidden')]);
                    end
                otherwise
                    values = (0:p.modulo - 1).';
                    bits = arrayfun(@(v) names(v + 1), bitget(repmat(values, 1, p.bits), repmat(p.bits:-1:1, numel(values), 1)), ...
                        'UniformOutput', false);
                    data = [num2cell(values), bits, repmat({''}, numel(values), 1)];
                    tbl.ColumnName = [{'Z'}, arrayfun(@(i) sprintf('Q%d', i), p.bits - 1:-1:0, 'UniformOutput', false), {' '}];
                    obj.UI.tablePanel.Title = app.t('workbench.countTable');
                    if def.direction > 0, sign = '+'; else, sign = '−'; end
                    obj.setEquation(sprintf('Z := (Z %s 1) mod %d', sign, p.modulo));
            end
            tbl.Data = data;
            tbl.ColumnWidth = [repmat({'1x'}, 1, size(data, 2) - 1), {app.fs(28)}];
            addStyle(tbl, uistyle('HorizontalAlignment', 'center'));
            obj.TableKind = def.category;
        end

        function simChanged(obj)
            %SIMCHANGED After every step: levels in the symbol and the highlighted table row.
            if ~isfield(obj.UI, 'table') || ~isvalid(obj.UI.table) || isempty(obj.Geo) || isempty(obj.Sim.Result)
                return
            end
            sim = obj.Sim;
            k = sim.displayStep();
            if k < 0 || ~isequal(obj.Geo.circuit.wires, sim.Circuit.wires)
                return
            end
            sig = sim.signalsAt(k);
            counts = sim.Result.counters(k + 1, :);
            dw.draw.updateLevels(obj.Geo, sim.Net, sig, counts, obj.App.LevelNames);
            nIn = sim.Net.nIn;
            switch obj.TableKind
                case {'gate', 'flipflop'}
                    row = sum(sig(1:nIn) .* 2 .^ (nIn - 1:-1:0)) + 1;
                otherwise
                    row = counts(1) + 1;
            end
            tbl = obj.UI.table;
            data = tbl.Data;
            if isempty(data) || ~isfinite(row) || row < 1 || row > size(data, 1)
                return
            end
            data(:, end) = {''};
            data{row, end} = '◀';
            tbl.Data = data;
            removeStyle(tbl);
            addStyle(tbl, uistyle('HorizontalAlignment', 'center'));
            addStyle(tbl, uistyle('BackgroundColor', [0.96 0.86 0.93], 'FontWeight', 'bold'), 'row', row);
            if size(data, 1) > 12
                scroll(tbl, 'row', row);
            end
        end
    end
end
