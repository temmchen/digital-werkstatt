function [traces, wrong] = findTraces(traces, check, yours)
%FINDTRACES Insert under every output of a task "find" the course of the student's equation.
%   check  result of dw.exercise.checkEquation; yours  @(name) label, e.g. 'Q*'
%   wrong.<id>_eq marks the steps that do not fit the diagram.
wrong = struct();
ids = fieldnames(check.got);
for i = 1:numel(ids)
    t = find(strcmp({traces.id}, ids{i}), 1);
    mine = traces(t);
    mine.id = [ids{i} '_eq'];
    mine.name = yours(mine.name);
    mine.label = yours(mine.label);
    mine.values = double(check.got.(ids{i}) == '1');
    mine.hatch(:) = false;
    traces = [traces(1:t), mine, traces(t + 1:end)];
    wrong.(mine.id) = check.wrong.(ids{i});
end
end
