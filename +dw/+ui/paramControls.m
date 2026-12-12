function paramControls(app, grid, kind, item, onChange, locked)
%PARAMCONTROLS Fill a two-column grid with the parameter controls of a block, input, output or probe.
%   kind: 'block' | 'input' | 'output' | 'probe'.  onChange(item) is called with the changed item.
%   locked: true if name and type of inputs/outputs must not be changed (exercise mode).
if nargin < 6
    locked = false;
end
delete(grid.Children);
grid.ColumnWidth = {'fit', '1x'};
fsz = app.fs(12);
row = 0;

    function label(text)
        row = row + 1;
        h = uilabel(grid, 'Text', text, 'FontSize', fsz);
        h.Layout.Row = row;
        h.Layout.Column = 1;
    end

    function place(h)
        h.Layout.Row = row;
        h.Layout.Column = 2;
    end

    function change(name, value)
        item.(name) = value;
        onChange(item);
    end

switch kind
    case 'block'
        def = dw.sim.registry().(item.type);
        p = dw.sim.blockParams(def, item);
        label(app.t('param.type'));
        place(uilabel(grid, 'Text', sprintf('%s (%s)', app.t(['block.' item.type]), item.id), 'FontSize', fsz, 'FontWeight', 'bold'));
        for i = 1:numel(def.params)
            spec = def.params(i);
            switch spec.kind
                case 'int'
                    label(app.t(['param.' spec.name]));
                    place(uispinner(grid, 'Limits', [spec.min spec.max], 'Value', p.(spec.name), 'FontSize', fsz, ...
                        'RoundFractionalValues', 'on', 'ValueChangedFcn', @(src, ~) change(spec.name, src.Value)));
                case 'enum'
                    label(app.t(['param.' spec.name]));
                    items = cellfun(@(c) app.t(['param.' spec.name '_' c]), spec.choices, 'UniformOutput', false);
                    place(uidropdown(grid, 'Items', items, 'ItemsData', spec.choices, 'Value', p.(spec.name), ...
                        'FontSize', fsz, 'ValueChangedFcn', @(src, ~) change(spec.name, src.Value)));
                case 'optint'
                    label(app.t(['param.' spec.name]));
                    sub = uigridlayout(grid, [1 2], 'ColumnWidth', {'fit', '1x'}, 'Padding', [0 0 0 0], 'ColumnSpacing', 4);
                    place(sub);
                    if strcmp(spec.name, 'modulo')
                        full = 2 ^ p.bits;
                        uilabel(sub, 'Text', '', 'FontSize', fsz);
                        uispinner(sub, 'Limits', [2 full], 'Value', p.modulo, 'FontSize', fsz, ...
                            'RoundFractionalValues', 'on', 'ValueChangedFcn', @(src, ~) change('modulo', src.Value));
                    else
                        active = ~isempty(p.(spec.name));
                        value = 0;
                        if active, value = p.(spec.name); end
                        uicheckbox(sub, 'Text', '', 'Value', active, ...
                            'ValueChangedFcn', @(src, ~) change(spec.name, pick(src.Value, max(value, 1), [])));
                        uispinner(sub, 'Limits', [spec.min spec.max], 'Value', value, 'FontSize', fsz, ...
                            'Enable', matlab.lang.OnOffSwitchState(active), 'RoundFractionalValues', 'on', ...
                            'ValueChangedFcn', @(src, ~) change(spec.name, src.Value));
                    end
                case 'pins'
                    label(app.t(['param.' spec.name]));
                    sub = uigridlayout(grid, [1 p.inputs], 'ColumnWidth', repmat({'fit'}, 1, p.inputs), ...
                        'Padding', [0 0 0 0], 'ColumnSpacing', 4);
                    place(sub);
                    for pin = 1:p.inputs
                        uicheckbox(sub, 'Text', sprintf('%d', pin), 'Value', any(p.negated == pin), 'FontSize', fsz, ...
                            'ValueChangedFcn', @(src, ~) change('negated', toggle(p.negated, pin, src.Value)));
                    end
            end
        end
    case 'input'
        label(app.t('param.type'));
        place(uilabel(grid, 'Text', sprintf('%s (%s)', app.t('param.inputOne'), item.id), 'FontSize', fsz, 'FontWeight', 'bold'));
        label(app.t('param.name'));
        place(uieditfield(grid, 'text', 'Value', item.name, 'FontSize', fsz, 'Enable', matlab.lang.OnOffSwitchState(~locked), ...
            'ValueChangedFcn', @(src, ~) change('name', cleanName(src.Value, item.id))));
        types = {'switch', 'pushbutton_no', 'pushbutton_nc', 'clock', 'const'};
        label(app.t('param.kind'));
        place(uidropdown(grid, 'Items', cellfun(@(c) app.t(['inputType.' c]), types, 'UniformOutput', false), ...
            'ItemsData', types, 'Value', item.type, 'FontSize', fsz, 'Enable', matlab.lang.OnOffSwitchState(~locked), ...
            'ValueChangedFcn', @(src, ~) change('type', src.Value)));
        if strcmp(item.type, 'clock')
            period = 2;
            high = 1;
            if isfield(item, 'period') && ~isempty(item.period), period = item.period; end
            if isfield(item, 'high') && ~isempty(item.high), high = min(item.high, period - 1); end
            label(app.t('param.period'));
            place(uispinner(grid, 'Limits', [2 64], 'Value', period, 'FontSize', fsz, 'RoundFractionalValues', 'on', ...
                'ValueChangedFcn', @(src, ~) change('period', src.Value)));
            label(app.t('param.high'));
            place(uispinner(grid, 'Limits', [1 max(1, period - 1)], 'Value', high, 'FontSize', fsz, ...
                'RoundFractionalValues', 'on', 'ValueChangedFcn', @(src, ~) change('high', src.Value)));
        elseif strcmp(item.type, 'const')
            value = isfield(item, 'value') && ~isempty(item.value) && item.value ~= 0;
            label(app.t('param.value'));
            place(uidropdown(grid, 'Items', {app.LevelNames(1), app.LevelNames(2)}, 'ItemsData', [0 1], 'Value', double(value), ...
                'FontSize', fsz, 'ValueChangedFcn', @(src, ~) change('value', src.Value)));
        end
    otherwise
        label(app.t('param.type'));
        place(uilabel(grid, 'Text', sprintf('%s (%s)', app.t(['param.' kind 'One']), item.id), 'FontSize', fsz, 'FontWeight', 'bold'));
        label(app.t('param.name'));
        place(uieditfield(grid, 'text', 'Value', item.name, 'FontSize', fsz, ...
            'Enable', matlab.lang.OnOffSwitchState(~locked || strcmp(kind, 'probe')), ...
            'ValueChangedFcn', @(src, ~) change('name', cleanName(src.Value, item.id))));
end
grid.RowHeight = repmat({'fit'}, 1, max(row, 1));
end

function value = pick(condition, a, b)
if condition
    value = a;
else
    value = b;
end
end

function list = toggle(list, pin, on)
list = setdiff(list, pin);
if on
    list = sort([list, pin]);
end
end

function name = cleanName(name, fallback)
name = strtrim(char(name));
if isempty(name)
    name = fallback;
end
if numel(name) > 16
    name = name(1:16);
end
end
