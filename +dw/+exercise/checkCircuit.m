function res = checkCircuit(ex, student)
%CHECKCIRCUIT Compare a student's circuit with the model circuit of the exercise.
%   Combinational model: all input combinations. Otherwise: the hidden test
%   stimulus ex.task.test (or the exercise stimulus). The student's circuit
%   must use the given inputs and outputs.
%   res.passed, res.points, res.maxPoints
%   res.mismatch  struct array: output, step, expected, got, inputs (levels at that step)
%   res.unstable  steps in which the student's circuit did not settle
%   res.error     message id if the circuit cannot be simulated ('' otherwise)
%   res.locked    'B1.modulo' etc.: parameters the task wants left at their default
%                 (task.locked) but the student has set; the check then fails
res = struct('passed', false, 'points', 0, 'maxPoints', 0, 'error', '', 'unstable', [], 'combinational', false, ...
    'locked', {{}}, ...
    'mismatch', struct('output', {}, 'step', {}, 'expected', {}, 'got', {}, 'inputs', {}));
% parameters the task wants left at their default (e.g. no modulo when the reset is to be built)
for i = 1:numel(student.blocks)
    b = student.blocks{i};
    for j = 1:numel(ex.task.locked)
        name = ex.task.locked{j};
        if isfield(b, name) && ~isempty(b.(name))
            res.locked{end + 1} = [b.id '.' name];
        end
    end
end
model = ex.circuit;
tt = dw.exercise.truthTable(model);
if tt.valid
    res.combinational = true;
    stim = struct();
    for i = 1:numel(tt.inputs)
        stim.(tt.inputs{i}) = char('0' + tt.in(:, i).');
    end
    nSteps = size(tt.in, 1);
else
    stim = ex.task.test;
    if isempty(fieldnames(stim))
        stim = ex.stimulus;
    end
    nSteps = [];
end
expected = dw.sim.simulate(model, stim, nSteps);
try
    got = dw.sim.simulate(student, stim, expected.steps);
catch err
    res.error = err.identifier;
    return
end
res.unstable = find(got.unstable) - 1;
inputIds = cellfun(@(s) s.id, model.inputs, 'UniformOutput', false);
for i = 1:numel(model.outputs)
    id = model.outputs{i}.id;
    e = dw.sim.signalString(expected, id);
    try
        g = dw.sim.signalString(got, id);
    catch
        g = repmat('?', 1, expected.steps);
    end
    bad = find(e ~= g | got.unstable);
    res.points = res.points + expected.steps - numel(bad);
    res.maxPoints = res.maxPoints + expected.steps;
    for k = bad
        levels = cellfun(@(in) dw.sim.signalString(expected, in), inputIds, 'UniformOutput', false);
        res.mismatch(end + 1) = struct('output', id, 'step', k - 1, 'expected', e(k), 'got', g(k), ...
            'inputs', cellfun(@(s) s(k), levels)); %#ok<AGROW>
    end
end
if ~isempty(res.locked)
    res.points = 0;
end
res.passed = res.maxPoints > 0 && res.points == res.maxPoints;
end
