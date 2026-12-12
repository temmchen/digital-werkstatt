classdef App < handle
    %APP Main window of the Digital-Werkstatt: workbench, switching function, circuit workshop,
    %   exercises, export.
    %   One uifigure, built in code only. Language, level names (0/1 or L/H)
    %   and presentation mode can be switched at run time; the window is
    %   then rebuilt while the views keep their state.

    properties (SetAccess = private)
        Fig
        T                       % dw.i18n.Translator
        Config
        LevelNames = '01'
        Scale = 1               % 1 = normal, 1.45 = presentation mode
        Workbench
        Logic
        Workshop
        Exercises
        ExportView
        TabGroup
        Tabs = struct()
        DataFolderOverride = ''
        Settings = struct('language', '', 'levelNames', '01', 'meta', struct('school', '', 'class', '', 'name', ''))
    end

    properties (Access = private)
        Building = false
    end

    methods
        function obj = App(varargin)
            opt = struct('Visible', true, 'Language', '', 'DataFolder', '');
            for i = 1:2:numel(varargin)
                opt.(varargin{i}) = varargin{i + 1};
            end
            obj.DataFolderOverride = opt.DataFolder;
            obj.Config = dw.config();
            obj.loadSettings();
            language = obj.Config.defaultLanguage;
            if ~isempty(obj.Settings.language), language = obj.Settings.language; end
            if ~isempty(opt.Language), language = opt.Language; end
            obj.T = dw.i18n.Translator(language);
            obj.LevelNames = obj.Settings.levelNames;

            obj.Fig = uifigure('Visible', 'off', 'Name', obj.t('app.title'), 'Position', [60 60 1280 720], ...
                'AutoResizeChildren', 'off', 'Color', [0.97 0.97 0.97]);
            if ~isMATLABReleaseOlderThan('R2025a')
                obj.Fig.Theme = 'light';
            end
            obj.Fig.CloseRequestFcn = @(~, ~) delete(obj);
            obj.Fig.SizeChangedFcn = @(~, ~) obj.onResize();

            obj.Workbench = dw.ui.Workbench(obj);
            obj.Logic = dw.ui.LogicView(obj);
            obj.Workshop = dw.ui.Workshop(obj);
            obj.Exercises = dw.ui.Exercises(obj);
            obj.ExportView = dw.ui.ExportView(obj);
            obj.build();
            obj.Workshop.restoreAutosave();
            if opt.Visible
                obj.Fig.Visible = 'on';
            end
            drawnow
            obj.onResize();
        end

        function delete(obj)
            views = {obj.Workbench, obj.Logic, obj.Workshop, obj.Exercises, obj.ExportView};
            for i = 1:numel(views)
                if ~isempty(views{i}) && isvalid(views{i})
                    delete(views{i});
                end
            end
            if ~isempty(obj.Fig) && isvalid(obj.Fig)
                delete(obj.Fig);
            end
        end

        function str = t(obj, key, varargin)
            str = obj.T.t(key, varargin{:});
        end

        function size = fs(obj, base)
            size = round(base * obj.Scale);
        end

        function style = diagramStyle(obj)
            if obj.Scale > 1
                style = dw.ui.TimingDiagram.style('beamer', obj.Config.accent);
            else
                style = dw.ui.TimingDiagram.style('screen', obj.Config.accent);
            end
        end

        function selectTab(obj, name)
            obj.TabGroup.SelectedTab = obj.Tabs.(name);
            drawnow
            obj.onResize();
        end

        function name = currentTab(obj)
            names = fieldnames(obj.Tabs);
            name = names{cellfun(@(n) obj.Tabs.(n) == obj.TabGroup.SelectedTab, names)};
        end

        function setLanguage(obj, code)
            obj.T.setLanguage(code);
            obj.Settings.language = code;
            obj.saveSettings();
            obj.build();
        end

        function setLevelNames(obj, names)
            obj.LevelNames = names;
            obj.Settings.levelNames = names;
            obj.saveSettings();
            obj.build();
        end

        function setPresentation(obj, on)
            obj.Scale = 1 + 0.45 * on;
            obj.build();
        end

        function setMeta(obj, meta)
            obj.Settings.meta = meta;
            obj.saveSettings();
        end

        function alert(obj, message, title)
            if nargin < 3
                title = obj.t('app.title');
            end
            if strcmp(obj.Fig.Visible, 'on')
                uialert(obj.Fig, message, title, 'Icon', 'info');
            end
        end

        function help(obj)
            name = obj.currentTab();
            obj.alert(obj.t(['help.' name]), [obj.t('app.help') ' – ' obj.t(['tab.' name])]);
        end

        function folder = dataFolder(obj)
            %DATAFOLDER Writable folder for settings and the autosaved circuit.
            if ~isempty(obj.DataFolderOverride)
                folder = obj.DataFolderOverride;
                return
            end
            folder = prefdir;
            if ~isfolder(folder)
                folder = tempdir;
            end
        end
    end

    methods (Access = private)
        function build(obj)
            %BUILD (Re)create all components; the views keep their state.
            obj.Building = true;
            selected = '';
            if ~isempty(fieldnames(obj.Tabs)) && isvalid(obj.TabGroup)
                selected = obj.currentTab();
            end
            obj.Workbench.detach();
            obj.Logic.detach();
            obj.Workshop.detach();
            obj.Exercises.detach();
            obj.ExportView.detach();
            delete(obj.Fig.Children);
            obj.Fig.Name = [obj.t('app.title') ' – ' obj.t('app.subtitle')];

            main = uigridlayout(obj.Fig, [2 1], 'RowHeight', {'fit', '1x'}, 'Padding', [6 6 6 6], 'RowSpacing', 4);
            bar = uigridlayout(main, [1 7], 'ColumnWidth', {'fit', '1x', 'fit', 'fit', 'fit', 'fit', 'fit'}, ...
                'Padding', [2 0 2 0], 'ColumnSpacing', 8);
            uilabel(bar, 'Text', obj.t('app.title'), 'FontSize', obj.fs(17), 'FontWeight', 'bold', ...
                'FontColor', obj.Config.accent);
            uilabel(bar, 'Text', obj.t('app.subtitle'), 'FontSize', obj.fs(12));
            codes = dw.i18n.Translator.available();
            names = cellfun(@(c) dw.i18n.Translator(c).t('language.name'), codes, 'UniformOutput', false);
            uidropdown(bar, 'Items', names, 'ItemsData', codes, 'Value', obj.T.Language, 'FontSize', obj.fs(12), ...
                'Tooltip', obj.t('app.language'), 'ValueChangedFcn', @(src, ~) obj.setLanguage(src.Value));
            uidropdown(bar, 'Items', {'0 / 1', 'L / H'}, 'ItemsData', {'01', 'LH'}, 'Value', obj.LevelNames, ...
                'FontSize', obj.fs(12), 'Tooltip', obj.t('app.levels'), ...
                'ValueChangedFcn', @(src, ~) obj.setLevelNames(src.Value));
            uibutton(bar, 'state', 'Text', obj.t('app.presentation'), 'Value', obj.Scale > 1, 'FontSize', obj.fs(12), ...
                'ValueChangedFcn', @(src, ~) obj.setPresentation(src.Value));
            uibutton(bar, 'Text', obj.t('app.help'), 'FontSize', obj.fs(12), 'ButtonPushedFcn', @(~, ~) obj.help());
            info = dw.version();
            uilabel(bar, 'Text', info.version, 'FontSize', obj.fs(10), 'FontColor', [0.45 0.45 0.45]);

            obj.TabGroup = uitabgroup(main, 'SelectionChangedFcn', @(~, ~) obj.onResize());
            obj.Tabs = struct();
            names = {'workbench', 'logic', 'workshop', 'exercises', 'export'};
            views = {obj.Workbench, obj.Logic, obj.Workshop, obj.Exercises, obj.ExportView};
            for i = 1:numel(names)
                obj.Tabs.(names{i}) = uitab(obj.TabGroup, 'Title', obj.t(['tab.' names{i}]));
                views{i}.build(obj.Tabs.(names{i}));
            end
            if ~isempty(selected)
                obj.TabGroup.SelectedTab = obj.Tabs.(selected);
            end
            obj.Building = false;
            drawnow
            obj.onResize();
        end

        function onResize(obj)
            if obj.Building || isempty(obj.TabGroup) || ~isvalid(obj.TabGroup)
                return
            end
            drawnow
            obj.Workbench.resize();
            obj.Logic.resize();
            obj.Workshop.resize();
            obj.Exercises.resize();
        end

        function loadSettings(obj)
            file = fullfile(obj.dataFolder(), 'DigitalWerkstatt-settings.json');
            if isfile(file)
                try
                    data = jsondecode(fileread(file));
                    names = fieldnames(data);
                    for i = 1:numel(names)
                        obj.Settings.(names{i}) = data.(names{i});
                    end
                catch
                    % unreadable settings are ignored; defaults apply
                end
            end
        end

        function saveSettings(obj)
            try
                fid = fopen(fullfile(obj.dataFolder(), 'DigitalWerkstatt-settings.json'), 'w', 'n', 'UTF-8');
                stored = obj.Settings;
                stored.meta.name = '';      % a student's name is never written to disk
                fwrite(fid, unicode2native(jsonencode(stored), 'UTF-8'), 'uint8');
                fclose(fid);
            catch
                % settings are a convenience; the app works without them
            end
        end
    end
end
