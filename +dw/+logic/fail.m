function fail(key, args, pos)
%FAIL Throw a switching-function error (identifier dw:logic:error).
%   The message carries key, args and pos as JSON; see dw.logic.errorInfo.
args = cellfun(@(a) num2str(a), args, 'UniformOutput', false);
info = struct('key', key, 'args', {args}, 'pos', pos);
throwAsCaller(MException('dw:logic:error', '%s', jsonencode(info)));
end
