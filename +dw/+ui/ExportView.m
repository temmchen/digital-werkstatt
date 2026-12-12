classdef ExportView < handle
    %EXPORTVIEW Tab "Export": protocol, worksheet, solution, diagram (PDF, PNG), raw data (CSV), TikZ.

    properties (SetAccess = private)
        App
        Source = 'workshop'     % 'workshop' | 'workbench' | 'exercise'
        Title = ''
        Date = ''
        Folder = ''
        Log = {}
    end

    properties (Access = private)
        UI = struct()
    end

    methods
        function obj = ExportView(app)
            obj.App = app;
            obj.Date = char(datetime('today', 'Format', 'dd.MM.yyyy'));
            obj.Folder = fullfile(pwd, 'DigitalWerkstatt-Export');
        end

        function detach(obj)
            obj.UI = struct();
        end

        function build(obj, parent)
            app = obj.App;
            f = @(n) app.fs(n);
            grid = uigridlayout(parent, [1 2], 'ColumnWidth', {f(430), '1x'}, 'Padding', [10 10 10 10], 'ColumnSpacing', 14);
            form = uigridlayout(grid, [9 2], 'ColumnWidth', {'fit', '1x'}, 'RowHeight', repmat({'fit'}, 1, 9), 'Padding', [0 0 0 0]);
            meta = app.Settings.meta;
            sources = {'workshop', 'workbench', 'exercise'};
            uilabel(form, 'Text', app.t('export.source'), 'FontSize', f(13), 'FontWeight', 'bold');
            uidropdown(form, 'Items', cellfun(@(s) app.t(['export.source_' s]), sources, 'UniformOutput', false), ...
                'ItemsData', sources, 'Value', obj.Source, 'FontSize', f(13), 'ValueChangedFcn', @(src, ~) obj.set('Source', src.Value));
            fields = {'title', obj.Title, @(v) obj.set('Title', v); 'school', meta.school, @(v) obj.setMeta('school', v); ...
                'class', meta.class, @(v) obj.setMeta('class', v); 'name', meta.name, @(v) obj.setMeta('name', v); ...
                'date', obj.Date, @(v) obj.set('Date', v); 'folder', obj.Folder, @(v) obj.set('Folder', v)};
            for i = 1:size(fields, 1)
                fn = fields{i, 3};
                uilabel(form, 'Text', app.t(['export.' fields{i, 1}]), 'FontSize', f(13));
                uieditfield(form, 'text', 'Value', fields{i, 2}, 'FontSize', f(13), 'ValueChangedFcn', @(src, ~) fn(src.Value));
            end
            note = uilabel(form, 'Text', app.t('export.note'), 'FontSize', f(11), 'WordWrap', 'on', 'FontColor', [0.35 0.35 0.35]);
            note.Layout.Column = [1 2];

            right = uigridlayout(grid, [3 1], 'RowHeight', {'fit', 'fit', '1x'}, 'Padding', [0 0 0 0]);
            buttons = uigridlayout(right, [2 4], 'Padding', [0 0 0 0], 'ColumnWidth', repmat({'1x'}, 1, 4), 'RowHeight', {f(40), f(40)});
            kinds = {'protocol', 'worksheet', 'solution', 'diagramPdf', 'diagramPng', 'csv', 'tikz', 'circuitJson'};
            for i = 1:numel(kinds)
                kind = kinds{i};
                uibutton(buttons, 'Text', app.t(['export.' kind]), 'FontSize', f(13), 'WordWrap', 'on', ...
                    'ButtonPushedFcn', @(~, ~) obj.runSafely(kind));
            end
            uilabel(right, 'Text', app.t('export.result'), 'FontSize', f(13), 'FontWeight', 'bold');
            obj.UI.log = uitextarea(right, 'Editable', 'off', 'FontSize', f(12), 'Value', dw.ui.Workshop.lines(obj.Log));
        end

        function folder = folder(obj)
            folder = obj.Folder;
            if ~isfolder(folder)
                mkdir(folder);
            end
        end

        function meta = meta(obj)
            meta = obj.App.Settings.meta;
            meta.date = obj.Date;
            meta.title = obj.Title;
        end

        function report(obj, file)
            %REPORT Show where the file was saved and how to download it in MATLAB Online.
            obj.Log = [{obj.App.t('pdf.savedTo', file), obj.App.t('pdf.onlineHint'), ''}, obj.Log];
            if isfield(obj.UI, 'log') && isvalid(obj.UI.log)
                obj.UI.log.Value = dw.ui.Workshop.lines(obj.Log);
            end
            if ~strcmp(obj.App.currentTab(), 'export')
                obj.App.alert(sprintf('%s\n\n%s', obj.App.t('pdf.savedTo', file), obj.App.t('pdf.onlineHint')));
            end
        end

        function setSource(obj, source)
            obj.Source = source;
        end

        function name = defaultName(obj, kind)
            %DEFAULTNAME File name (without folder) proposed for an export kind.
            [circuit, ~, ex] = obj.sourceData();
            extensions = struct('protocol', 'pdf', 'worksheet', 'pdf', 'solution', 'pdf', 'diagramPdf', 'pdf', ...
                'diagramPng', 'png', 'csv', 'csv', 'tikz', 'tex', 'circuitJson', 'json');
            name = regexprep(lower(obj.pickTitle(circuit, ex)), '[^a-z0-9]+', '-');
            name = regexprep(name, '^-+|-+$', '');
            if isempty(name), name = 'schaltung'; end
            name = sprintf('%s_%s_%s.%s', lower(kind), name, char(datetime('today', 'Format', 'yyyy-MM-dd')), extensions.(kind));
        end

        function file = run(obj, kind, file)
            %RUN Create one export file; returns its name.
            app = obj.App;
            [circuit, result, ex] = obj.sourceData();
            if nargin < 3
                file = fullfile(obj.folder(), obj.defaultName(kind));
            end
            args = {'Language', app.T.Language, 'LevelNames', app.LevelNames};
            labelMode = 'both';
            if ~isempty(ex) || strcmp(obj.Source, 'workbench')
                labelMode = 'name';
            end
            switch kind
                case 'protocol'
                    dw.export.protocol(circuit, file, args{:}, 'Meta', obj.meta(), 'Result', result, 'LabelMode', labelMode);
                case {'worksheet', 'solution'}
                    if isempty(ex)
                        ex = dw.export.asExercise(circuit, obj.pickTitle(circuit, ex));
                    end
                    dw.export.worksheet(ex, file, args{:}, 'Meta', obj.meta(), 'Solution', strcmp(kind, 'solution'));
                case 'circuitJson'
                    dw.io.saveCircuit(circuit, file);
                otherwise
                    dw.export.diagram(result, file, args{:}, 'LabelMode', labelMode);
            end
            obj.report(file);
        end
    end

    methods (Access = private)
        function set(obj, name, value)
            obj.(name) = strtrim(char(value));
        end

        function setMeta(obj, name, value)
            meta = obj.App.Settings.meta;
            meta.(name) = strtrim(char(value));
            obj.App.setMeta(meta);
        end

        function runSafely(obj, kind)
            try
                obj.run(kind);
            catch err
                obj.App.alert(err.message);
            end
        end

        function title = pickTitle(obj, circuit, ex)
            title = obj.Title;
            if isempty(title)
                if ~isempty(ex)
                    title = obj.App.T.pick(ex.title);
                else
                    title = obj.App.T.pick(circuit.title);
                end
            end
            if isempty(title)
                title = obj.App.t(['export.source_' obj.Source]);
            end
        end

        function [circuit, result, ex] = sourceData(obj)
            app = obj.App;
            ex = [];
            switch obj.Source
                case 'workbench'
                    sim = app.Workbench.Sim;
                    circuit = sim.Circuit;
                    circuit.stimulus = sim.stimulus();
                    result = dw.sim.simulate(circuit, circuit.stimulus, sim.Steps);
                case 'exercise'
                    ex = app.Exercises.Current;
                    circuit = ex.circuit;
                    result = dw.sim.simulate(circuit, ex.stimulus);
                otherwise
                    circuit = app.Workshop.circuitWithStimulus();
                    result = app.Workshop.currentResult();
            end
        end
    end
end
