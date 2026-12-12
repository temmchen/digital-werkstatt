function level = inputLevel(input, pattern, k)
%INPUTLEVEL Signal level of one circuit input at step k (k = 0, 1, 2, ...).
%   pattern is the stimulus string of '0'/'1' (may be empty or shorter than
%   the simulation). Beyond its end: a switch keeps its last level, a
%   push-button returns to rest (NO: 0, NC: 1), a clock follows its period
%   and a constant keeps its value.
if k < numel(pattern)
    level = pattern(k + 1) == '1';
    return
end
switch input.type
    case 'clock'
        period = 2;
        high = 1;
        if isfield(input, 'period') && ~isempty(input.period), period = max(2, round(input.period)); end
        if isfield(input, 'high') && ~isempty(input.high), high = round(input.high); end
        high = min(max(high, 1), period - 1);
        level = mod(k, period) >= period - high;
    case 'const'
        level = isfield(input, 'value') && ~isempty(input.value) && input.value ~= 0;
    case 'pushbutton_nc'
        level = true;
    case 'pushbutton_no'
        level = false;
    otherwise
        level = ~isempty(pattern) && pattern(end) == '1';
end
end
