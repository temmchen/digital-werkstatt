function file = worksheet(exercise, file, varargin)
%WORKSHEET Worksheet (task), solution sheet or result sheet for an exercise as PDF.
%   dw.export.worksheet(exercise, file, 'Solution', false, 'Language', 'de', 'Meta', meta)
%   exercise: exercise struct (dw.exercise.load), file name or id. The
%   solution is always computed by the simulator from the exercise circuit.
%   'Answer', struct('traces', ..., 'table', ..., 'points', [p max]) prints
%   a student's answer with the wrong steps marked (result sheet).
%   dw.export.worksheet(dw.export.asExercise(circuit, title), file) makes a
%   worksheet from any circuit.
opt = struct('Language', dw.config().defaultLanguage, 'Meta', struct(), 'Solution', false, ...
    'LevelNames', '01', 'Answer', []);
for i = 1:2:numel(varargin)
    opt.(varargin{i}) = varargin{i + 1};
end
if ischar(exercise) || isstring(exercise)
    exercise = dw.exercise.load(char(exercise));
elseif ~isfield(exercise, 'file') && ~isfield(exercise.task, 'free')
    exercise = dw.exercise.load(exercise.file);
end
ex = exercise;
tr = dw.i18n.Translator(opt.Language);
circuit = ex.circuit;
result = dw.sim.simulate(circuit, ex.stimulus);
task = ex.task;
isResult = ~isempty(opt.Answer);
% always one A4 page (portrait); a long sheet is shrunk as a whole
file = dw.export.onePage(@(scale) build(ex, opt, tr, result, isResult, scale), file);
end

function doc = build(ex, opt, tr, result, isResult, scale)
circuit = ex.circuit;
task = ex.task;
doc = dw.export.Document(tr, 'portrait', scale);
names = fieldnames(opt.Meta);
for i = 1:numel(names)
    doc.Meta.(names{i}) = opt.Meta.(names{i});
end
if opt.Solution
    doc.Kind = tr.t('pdf.solution');
elseif isResult
    doc.Kind = tr.t('pdf.result');
else
    doc.Kind = tr.t('pdf.worksheet');
end
doc.ShowFields = ~opt.Solution;
title = tr.pick(ex.title);
if ~isempty(ex.id)
    title = sprintf('%s – %s', tr.t('pdf.exercise', ex.id), title);
end
doc.Title = title;
doc.newPage();

text = tr.pick(ex.text);
if ~opt.Solution && ~isempty(text)
    doc.heading(tr.t('pdf.task'));
    doc.paragraph(text);
end
if isResult && isfield(opt.Answer, 'points') && ~isempty(opt.Answer.points)
    doc.paragraph(tr.t('exercise.points', opt.Answer.points(1), opt.Answer.points(2)), 'FontWeight', 'bold');
end

isFind = isfield(task, 'find') && ~isempty(task.find);      % the circuit would give the answer away
showCircuit = opt.Solution || ~(task.build && isempty(task.faulty) || isFind);
if showCircuit
    doc.heading(tr.t('pdf.circuit'));
    if ~opt.Solution && ~isempty(task.faulty)
        doc.addSchematic(task.faulty);
    else
        doc.addSchematic(circuit);
    end
elseif ~isResult && ~isFind
    % build task: only inputs and outputs are given, room to draw
    doc.heading(tr.t('pdf.circuit'));
    doc.paragraph(tr.t('pdf.buildHint'), 'FontAngle', 'italic');
    scaffold = circuit;
    scaffold.blocks = {};
    scaffold.wires = {};
    scaffold.probes = {};
    doc.addSchematic(scaffold);
end

tt = dw.exercise.truthTable(circuit);
if tt.valid && (task.table || task.build || ~isempty(task.faulty))
    doc.heading(tr.t('pdf.truthTable'));
    if isResult && task.table && isfield(opt.Answer, 'table') && ~isempty(opt.Answer.table)
        check = dw.exercise.checkTable(ex, opt.Answer.table);
        doc.addTruthTable(tt, opt.Answer.table, opt.LevelNames, check.wrong);
    elseif opt.Solution || ~isempty(task.faulty)
        doc.addTruthTable(tt, tt.out, opt.LevelNames);
    else
        doc.addTruthTable(tt, nan(size(tt.out)), opt.LevelNames);
    end
end

hasTraces = ~isempty(task.draw) || ~isempty(task.counters);
if hasTraces || opt.Solution || isFind || ~tt.valid
    if result.steps > 0 && (hasTraces || ~isempty(fieldnames(ex.stimulus)))
        doc.heading(tr.t('diagram.title'));
        if isResult && isFind && isfield(opt.Answer, 'find') && ~isempty(strtrim(opt.Answer.find))
            check = dw.exercise.checkEquation(ex, opt.Answer.find);
            shown = result;
            [shown.traces, wrong] = dw.exercise.findTraces(result.traces, check, @(n) tr.t('exercise.findYours', n));
            doc.addDiagram(shown, 'LabelMode', 'name', 'LevelNames', opt.LevelNames, 'Wrong', wrong);
            doc.paragraph(tr.t('pdf.wrongLegend'), 'FontSize', 8, 'FontAngle', 'italic');
        elseif opt.Solution || ~hasTraces
            doc.addDiagram(result, 'LabelMode', 'name', 'LevelNames', opt.LevelNames);
        elseif isResult
            check = dw.exercise.checkTraces(ex, opt.Answer.traces);
            shown = result;
            shown.traces = dw.exercise.answerTraces(ex, result, opt.Answer.traces);
            doc.addDiagram(shown, 'LabelMode', 'name', 'LevelNames', opt.LevelNames, 'RowHeight', 27, ...
                'Guides', task.draw, 'Wrong', check.wrong);
            doc.paragraph(tr.t('pdf.wrongLegend'), 'FontSize', 8, 'FontAngle', 'italic');
        else
            hint = tr.t('pdf.drawHint');
            for i = 1:numel(task.counters)
                hint = [hint ' ' tr.t('pdf.counterHint', [task.counters{i} ' · Z'])]; %#ok<AGROW>
            end
            doc.paragraph(hint, 'FontAngle', 'italic');
            doc.addDiagram(result, 'Blank', [task.draw, task.counters], 'LabelMode', 'name', ...
                'LevelNames', opt.LevelNames, 'RowHeight', 27);
        end
    end
end

if isFind
    if opt.Solution, doc.heading(tr.t('pdf.equation')); else, doc.heading(tr.t('exercise.findLabel')); end
    if opt.Solution
        lines = strsplit(dw.exercise.findSolutionText(ex, result), newline);
        for i = 1:numel(lines)
            doc.paragraph(lines{i}, 'FontSize', 12, 'FontWeight', 'bold');
        end
    elseif isResult && isfield(opt.Answer, 'find') && ~isempty(strtrim(opt.Answer.find))
        check = dw.exercise.checkEquation(ex, opt.Answer.find);
        lines = strtrim(strsplit(strrep(opt.Answer.find, ';', newline), newline));
        lines = lines(~cellfun(@isempty, lines));
        for i = 1:numel(lines)
            doc.paragraph(lines{i}, 'FontSize', 12, 'FontWeight', 'bold');
        end
        if ~isempty(check.error)
            doc.paragraph(tr.t(check.error.key, check.error.args{:}), 'FontAngle', 'italic');
        else
            doc.paragraph(tr.t('exercise.points', check.points, check.maxPoints), 'FontAngle', 'italic');
        end
    else
        for i = 1:numel(task.find)
            for j = 1:numel(circuit.outputs)
                if strcmp(circuit.outputs{j}.id, task.find{i})
                    doc.paragraph([circuit.outputs{j}.name ' = '], 'FontSize', 12, 'FontWeight', 'bold');
                end
            end
            doc.addLines(1);
        end
    end
end

if opt.Solution
    hints = tr.pick(ex.hints);
    if ~isempty(hints)
        doc.heading(tr.t('pdf.explanation'));
        for i = 1:numel(hints)
            doc.paragraph(hints{i}, 'Indent', 4, 'Bullet', '•');
        end
    end
end
practice = tr.pick(ex.practice);
if ~isempty(practice)
    doc.heading(tr.t('pdf.practice'));
    doc.paragraph(practice);
end
end
