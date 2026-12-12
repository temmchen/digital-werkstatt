function n = node(op, arg)
%NODE Expression node: node('var', name), node('const', 0|1), node(op, {args}).
n = struct('op', op, 'name', '', 'value', 0, 'args', {{}});
switch op
    case 'var', n.name = arg;
    case 'const', n.value = double(arg ~= 0);
    otherwise, n.args = arg;
end
end
