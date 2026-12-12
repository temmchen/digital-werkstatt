function res = checkTraces(ex, answer)
%CHECKTRACES Compare drawn traces with the simulator's solution.
%   answer.<id>: char row of '0', '1' or '?' (not drawn) for every id in
%   ex.task.draw; counters: numeric row (NaN = empty) for ids in ex.task.counters.
%   res.wrong.<id>  logical row, true where a step is wrong or missing
%   res.points, res.maxPoints, res.passed
result = dw.sim.simulate(ex.circuit, ex.stimulus);
res = struct('wrong', struct(), 'points', 0, 'maxPoints', 0, 'passed', false, 'solution', struct());
ids = ex.task.draw;
for i = 1:numel(ids)
    expected = dw.sim.signalString(result, ids{i});
    given = repmat('?', 1, result.steps);
    if isfield(answer, ids{i})
        a = char(answer.(ids{i}));
        given(1:min(end, numel(a))) = a(1:min(end, result.steps));
    end
    wrong = given ~= expected;
    res.wrong.(ids{i}) = wrong;
    res.solution.(ids{i}) = expected;
    res.points = res.points + nnz(~wrong);
    res.maxPoints = res.maxPoints + result.steps;
end
blockIds = {result.net.blocks.id};
for i = 1:numel(ex.task.counters)
    id = ex.task.counters{i};
    expected = result.counters(:, strcmp(blockIds, id)).';
    given = nan(1, result.steps);
    if isfield(answer, id)
        a = double(answer.(id));
        given(1:min(end, numel(a))) = a(1:min(end, result.steps));
    end
    wrong = ~(given == expected);
    res.wrong.(id) = wrong;
    res.solution.(id) = expected;
    res.points = res.points + nnz(~wrong);
    res.maxPoints = res.maxPoints + result.steps;
end
res.passed = res.maxPoints > 0 && res.points == res.maxPoints;
end
