function circuit = load(name)
%LOAD Read a circuit: a JSON file, an example name or an exercise id.
%   c = dw.load('meine_schaltung.json')     file (format "digital-werkstatt/1")
%   c = dw.load('3_selbsthaltung')          example from shared/examples
%   c = dw.load('3.2')                      model circuit of exercise 3.2 with its input patterns
%   See also dw.run, dw.show, dw.table.
name = char(name);
if isfile(name)
    circuit = dw.io.loadCircuit(name);
    return
end
example = fullfile(dw.root(), 'shared', 'examples', name);
if ~endsWith(example, '.json')
    example = [example '.json'];
end
if isfile(example)
    circuit = dw.io.loadCircuit(example);
elseif ~isempty(regexp(name, '^\d+\.\d+$', 'once'))
    ex = dw.exercise.load(name);
    circuit = ex.circuit;
    circuit.title = ex.title;
else
    error('dw:load:notFound', 'Neither a file, an example nor an exercise: "%s".', name);
end
end
