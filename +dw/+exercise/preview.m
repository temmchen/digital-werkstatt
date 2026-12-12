function preview(idOrFile, folder)
%PREVIEW Write PNG pictures of an exercise (circuit, faulty circuit, timing diagram) for a visual check.
ex = dw.exercise.load(idOrFile);
if ~isfolder(folder)
    mkdir(folder);
end
base = fullfile(folder, strrep(ex.id, '.', '_'));
drawCircuit(ex.circuit, [base '_circuit.png']);
if ~isempty(ex.task.faulty)
    drawCircuit(ex.task.faulty, [base '_faulty.png']);
end
stim = ex.stimulus;
if isempty(fieldnames(stim)) && ~isempty(fieldnames(ex.task.test))
    stim = ex.task.test;
end
result = dw.sim.simulate(ex.circuit, stim);
style = dw.ui.TimingDiagram.style('screen');
height = dw.ui.TimingDiagram.preferredHeight(result.traces, style);
fig = figure('Visible', 'off', 'Units', 'points', 'Position', [0 0 max(500, 60 + 22 * result.steps) height], 'Color', 'w');
if ~isMATLABReleaseOlderThan('R2025a'), theme(fig, 'light'); end
ax = axes(fig, 'Units', 'normalized', 'Position', [0 0 1 1]);
d = dw.ui.TimingDiagram(ax, 'ShowValue', false);
d.setData(result);
d.showAll();
exportgraphics(fig, [base '_diagram.png'], 'Resolution', 100);
close(fig);
end

function drawCircuit(circuit, file)
geo = dw.draw.layout(circuit);
ext = geo.extent;
unit = 16;
fig = figure('Visible', 'off', 'Units', 'points', 'Color', 'w', ...
    'Position', [0 0 (ext(3) - ext(1)) * unit, (ext(4) - ext(2)) * unit]);
if ~isMATLABReleaseOlderThan('R2025a'), theme(fig, 'light'); end
ax = axes(fig, 'Units', 'normalized', 'Position', [0 0 1 1]);
dw.draw.schematic(ax, circuit, 'Unit', unit);
exportgraphics(fig, file, 'Resolution', 110);
close(fig);
end
