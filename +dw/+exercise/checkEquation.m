function res = checkEquation(ex, text)
%CHECKEQUATION Task "find": the student's equations against the given timing diagram.
%   Every equation is evaluated at every step with the input values of the diagram;
%   a step counts when it gives the output of the diagram. Same as checkEquation in exercise.js.
%   res.wrong.<id>  logical row (true = step does not fit)
%   res.got.<id>    char row of the student's course ('0'/'1')
%   res.error       [] or struct key, args (syntax, unknown name, missing output)
result = dw.sim.simulate(ex.circuit, ex.stimulus);
[~, solution] = dw.exercise.findSolutionText(ex, result);
res = struct('wrong', struct(), 'got', struct(), 'points', 0, 'maxPoints', 0, 'passed', false, ...
    'error', [], 'solution', solution);
outs = {};
for j = 1:numel(ex.task.find)
    id = ex.task.find{j};
    for i = 1:numel(ex.circuit.outputs)
        if strcmp(ex.circuit.outputs{i}.id, id), outs{end + 1} = ex.circuit.outputs{i}; end %#ok<AGROW>
    end
    res.wrong.(id) = true(1, result.steps);
    res.maxPoints = res.maxPoints + result.steps;
end
try
    [used, equations] = dw.logic.parse(text);
catch err
    if ~strcmp(err.identifier, 'dw:logic:error'), rethrow(err), end
    info = dw.logic.errorInfo(err);
    res.error = struct('key', info.key, 'args', {info.args});
    return
end
names = cellfun(@(s) s.name, ex.circuit.inputs, 'UniformOutput', false);
unknown = setdiff(used, names, 'stable');
if ~isempty(unknown)
    res.error = struct('key', 'exercise.findUnknown', 'args', {{unknown{1}, strjoin(names, ', ')}});
    return
end
cols = cellfun(@(s) dw.sim.signalString(result, s.id), ex.circuit.inputs, 'UniformOutput', false);
for j = 1:numel(outs)
    o = outs{j};
    k = find(strcmp({equations.name}, o.name), 1);
    if isempty(k) && numel(outs) == 1 && numel(equations) == 1
        k = 1;      % one equation without a name belongs to the only output
    end
    if isempty(k)
        if isempty(res.error)
            res.error = struct('key', 'exercise.findMissing', 'args', {{o.name}});
        end
        continue
    end
    expected = dw.sim.signalString(result, o.id);
    got = repmat('0', 1, result.steps);
    for step = 1:result.steps
        values = cellfun(@(c) double(c(step) == '1'), cols);
        got(step) = char('0' + dw.logic.evaluate(equations(k).ast, names, values));
    end
    res.wrong.(o.id) = got ~= expected;
    res.got.(o.id) = got;
    res.points = res.points + nnz(got == expected);
end
res.passed = isempty(res.error) && res.points == res.maxPoints;
end
