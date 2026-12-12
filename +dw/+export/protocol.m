function file = protocol(circuit, file, varargin)
%PROTOCOL Lab protocol as PDF: circuit diagram, block list, timing diagram, observations.
%   dw.export.protocol(circuit, file, 'Language', 'de', 'Meta', meta, 'Result', result)
opt = struct('Language', dw.config().defaultLanguage, 'Meta', struct(), 'Result', [], ...
    'LabelMode', 'both', 'LevelNames', '01');
for i = 1:2:numel(varargin)
    opt.(varargin{i}) = varargin{i + 1};
end
circuit = dw.io.normalizeCircuit(circuit);
tr = dw.i18n.Translator(opt.Language);
if isempty(opt.Result)
    opt.Result = dw.sim.simulate(circuit);
end
% always one A4 page (portrait); a long protocol is shrunk as a whole
file = dw.export.onePage(@(scale) build(circuit, opt, tr, scale), file);
end

function doc = build(circuit, opt, tr, scale)
doc = dw.export.Document(tr, 'portrait', scale);
doc.Meta = mergeMeta(doc.Meta, opt.Meta);
doc.Kind = tr.t('pdf.protocol');
doc.Title = tr.pick(circuit.title);
if isfield(opt.Meta, 'title') && ~isempty(opt.Meta.title)
    doc.Title = opt.Meta.title;
end
doc.newPage();

doc.heading(tr.t('pdf.circuit'));
doc.addSchematic(circuit);
doc.heading(tr.t('pdf.blockList'));
doc.addTable({tr.t('pdf.colId'), tr.t('pdf.colName'), tr.t('pdf.colParams')}, ...
    dw.export.blockRows(circuit, tr), [1 3 8]);
tt = dw.exercise.truthTable(circuit);
if tt.valid
    doc.heading(tr.t('pdf.equation'));
    for i = 1:numel(tt.outputs)
        expr = dw.sim.expression(circuit, tt.outputs{i});
        if ~isempty(expr)
            doc.paragraph([tt.outputNames{i} ' = ' expr], 'FontWeight', 'bold');
        end
    end
    doc.heading(tr.t('pdf.truthTable'));
    doc.addTruthTable(tt, tt.out, opt.LevelNames);
end
doc.heading(tr.t('diagram.title'));
doc.addDiagram(opt.Result, 'LabelMode', opt.LabelMode, 'LevelNames', opt.LevelNames);
doc.heading(tr.t('pdf.observations'));
doc.addLines(5);
end

function meta = mergeMeta(meta, extra)
names = fieldnames(extra);
for i = 1:numel(names)
    meta.(names{i}) = extra.(names{i});
end
end
