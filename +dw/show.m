function fig = show(what, varargin)
%SHOW Open a window with the circuit diagram and the timing diagram.
%   dw.show(r)                 result of dw.run
%   dw.show(c)                 circuit (simulated with its stored patterns)
%   dw.show(r, 'LevelNames', 'LH', 'Language', 'fr')
%   See also dw.load, dw.run, dw.table.
opt = struct('LevelNames', '01', 'Language', dw.config().defaultLanguage);
for i = 1:2:numel(varargin)
    opt.(varargin{i}) = varargin{i + 1};
end
if ischar(what) || isstring(what)
    what = dw.load(what);
end
if isfield(what, 'traces')
    result = what;
else
    result = dw.run(what);
end
tr = dw.i18n.Translator(opt.Language);
circuit = result.net.circuit;
title = tr.pick(circuit.title);
if isempty(title)
    title = tr.t('app.title');
end
fig = uifigure('Name', title, 'Position', [80 80 1100 680], 'Color', 'w');
if ~isMATLABReleaseOlderThan('R2025a')
    fig.Theme = 'light';
end
grid = uigridlayout(fig, [2 1], 'RowHeight', {'1x', '1.3x'});
axS = uiaxes(grid);
axS.Toolbar.Visible = 'off';
disableDefaultInteractivity(axS);
axD = uiaxes(grid);
axD.Toolbar.Visible = 'off';
disableDefaultInteractivity(axD);
drawnow
dw.draw.schematic(axS, circuit, 'Accent', dw.config().accent);
d = dw.ui.TimingDiagram(axD, 'Style', dw.ui.TimingDiagram.style('screen', dw.config().accent), 'LevelNames', opt.LevelNames, 'StepLabel', tr.t('diagram.step'));
d.setData(result);
d.showAll();
if nargout == 0
    clear fig
end
end
