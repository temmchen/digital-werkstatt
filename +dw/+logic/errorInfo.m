function info = errorInfo(err)
%ERRORINFO key, args (cell of char) and pos (0-based, -1 = none) of a dw:logic:error.
info = jsondecode(err.message);
if isempty(info.args)
    info.args = cell(1, 0);
elseif ~iscell(info.args)
    info.args = cellstr(info.args);
end
info.args = reshape(info.args, 1, []);
end
