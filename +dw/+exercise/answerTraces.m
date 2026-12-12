function traces = answerTraces(ex, result, answer)
%ANSWERTRACES Traces of the solution in which the task traces show the student's answer.
%   answer.<id>: char row of '0', '1', '?' for ex.task.draw; numeric row (NaN = empty) for ex.task.counters.
traces = result.traces;
for t = 1:numel(traces)
    id = traces(t).id;
    if any(strcmp(id, ex.task.draw))
        values = nan(1, result.steps);
        if isfield(answer, id)
            a = char(answer.(id));
            a(end + 1:result.steps) = '?';
            values(a(1:result.steps) == '0') = 0;
            values(a(1:result.steps) == '1') = 1;
        end
        traces(t).values = values;
        traces(t).hatch(:) = false;
    elseif any(strcmp(id, ex.task.counters)) && strcmp(traces(t).kind, 'bus')
        values = nan(1, result.steps);
        if isfield(answer, id)
            a = double(answer.(id));
            a(end + 1:result.steps) = NaN;
            values = a(1:result.steps);
        end
        traces(t).values = values;
        traces(t).hatch(:) = false;
    end
end
end
