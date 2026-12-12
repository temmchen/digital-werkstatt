function res = checkTable(ex, answer)
%CHECKTABLE Compare a filled-in truth table with the simulator's table.
%   answer: 2^n-by-m matrix of 0, 1 or NaN (empty).
tt = dw.exercise.truthTable(ex.circuit);
res = struct('wrong', [], 'points', 0, 'maxPoints', numel(tt.out), 'passed', false, 'solution', tt.out);
given = nan(size(tt.out));
rows = min(size(answer, 1), size(given, 1));
cols = min(size(answer, 2), size(given, 2));
given(1:rows, 1:cols) = answer(1:rows, 1:cols);
res.wrong = ~(given == tt.out);
res.points = nnz(~res.wrong);
res.passed = tt.valid && res.points == res.maxPoints;
end
