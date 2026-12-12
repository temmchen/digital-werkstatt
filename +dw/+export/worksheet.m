function file = worksheet(exercise, file, varargin)
%WORKSHEET Worksheet (task version) or solution sheet for an exercise as PDF.
%   dw.export.worksheet(exercise, file, 'Solution', false, 'Language', 'de', 'Meta', meta)
%   exercise: decoded exercise file (struct) or file name. The solution is
%   always computed by the simulator from the exercise circuit.
opt = struct('Language', dw.config().defaultLanguage, 'Meta', struct(), 'Solution', false, ...
    'LevelNames', '01');
for i = 1:2:numel(varargin)
    opt.(varargin{i}) = varargin{i + 1};
end
if ischar(exercise) || isstring(exercise)
    exercise = jsondecode(fileread(exercise));
end
tr = dw.i18n.Translator(opt.Language);
circuit = dw.io.normalizeCircuit(exercise.circuit);
result = dw.sim.simulate(circuit, exercise.stimulus);

blank = {};
counters = {};
if isfield(exercise, 'task')
    if isfield(exercise.task, 'draw'), blank = reshape(cellstr(exercise.task.draw), 1, []); end
    if isfield(exercise.task, 'counters'), counters = reshape(cellstr(exercise.task.counters), 1, []); end
end

orientation = 'portrait';
if result.steps > 70
    orientation = 'landscape';
end
doc = dw.export.Document(tr, orientation);
names = fieldnames(opt.Meta);
for i = 1:numel(names)
    doc.Meta.(names{i}) = opt.Meta.(names{i});
end
if opt.Solution
    doc.Kind = tr.t('pdf.solution');
else
    doc.Kind = tr.t('pdf.worksheet');
end
doc.ShowFields = ~opt.Solution;
doc.Title = sprintf('%s – %s', tr.t('pdf.exercise', exercise.id), tr.pick(exercise.title));
doc.newPage();

if ~opt.Solution
    doc.heading(tr.t('pdf.task'));
    doc.paragraph(tr.pick(exercise.text));
end
doc.heading(tr.t('pdf.circuit'));
doc.addSchematic(circuit);
doc.heading(tr.t('diagram.title'));
if opt.Solution
    doc.addDiagram(result, 'LabelMode', 'name', 'LevelNames', opt.LevelNames);
    doc.heading(tr.t('pdf.explanation'));
    hints = tr.pick(exercise.hints);
    for i = 1:numel(hints)
        doc.paragraph(hints{i}, 'Indent', 4, 'Bullet', '•');
    end
else
    hint = tr.t('pdf.drawHint');
    for i = 1:numel(counters)
        hint = [hint ' ' tr.t('pdf.counterHint', [counters{i} ' · Z'])]; %#ok<AGROW>
    end
    doc.paragraph(hint, 'FontAngle', 'italic');
    doc.addDiagram(result, 'Blank', [blank, counters], 'LabelMode', 'name', 'LevelNames', opt.LevelNames, ...
        'RowHeight', 27);
end
if isfield(exercise, 'practice')
    doc.heading(tr.t('pdf.practice'));
    doc.paragraph(tr.pick(exercise.practice));
end
file = doc.finish(file);
end
