function ex = load(idOrFile)
%LOAD Read one exercise by id ('3.2') or file name and normalise it.
%   ex.circuit   model circuit (normalised)
%   ex.task      .draw (output ids to draw), .counters (bus traces to fill in),
%                .find (output ids: read the diagram, write the equation),
%                .table (true: fill in the truth table), .build (true: build the circuit),
%                .test (hidden stimulus for sequential build tasks),
%                .faulty (circuit with one wrong block, fault finding), .free (true: free task)
if isfile(idOrFile)
    file = idOrFile;
else
    items = dw.exercise.list();
    k = find(strcmp({items.id}, idOrFile), 1);
    if isempty(k)
        error('dw:exercise:unknown', 'Unknown exercise "%s".', idOrFile);
    end
    file = items(k).file;
end
ex = jsondecode(fileread(file));
if ~strcmp(ex.format, 'digital-werkstatt-exercise/1')
    error('dw:exercise:badFormat', 'Unsupported exercise format "%s".', ex.format);
end
ex.file = file;
ex.circuit = dw.io.normalizeCircuit(ex.circuit);
if ~isfield(ex, 'stimulus') || isempty(ex.stimulus)
    ex.stimulus = struct();
end
ex.circuit.stimulus = ex.stimulus;
task = struct('draw', {{}}, 'counters', {{}}, 'find', {{}}, 'table', false, 'build', false, ...
    'test', struct(), 'faulty', [], 'free', false, 'blocks', {{}}, 'locked', {{}});
if isfield(ex, 'task') && ~isempty(ex.task)
    names = fieldnames(ex.task);
    for i = 1:numel(names)
        value = ex.task.(names{i});
        if any(strcmp(names{i}, {'draw', 'counters', 'find', 'blocks', 'locked'}))
            value = reshape(cellstr(value), 1, []);
        end
        task.(names{i}) = value;
    end
end
if ~isempty(task.faulty)
    task.faulty = dw.io.normalizeCircuit(task.faulty);
end
ex.task = task;
end
