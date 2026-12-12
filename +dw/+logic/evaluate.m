function v = evaluate(ast, names, values)
%EVALUATE Value (0 or 1) of an expression; names{i} has the value values(i).
switch ast.op
    case 'var'
        v = double(values(strcmp(names, ast.name)) ~= 0);
    case 'const'
        v = ast.value;
    case 'not'
        v = 1 - dw.logic.evaluate(ast.args{1}, names, values);
    case 'and'
        v = 1;
        for i = 1:numel(ast.args)
            v = v * dw.logic.evaluate(ast.args{i}, names, values);
        end
    case 'or'
        v = 0;
        for i = 1:numel(ast.args)
            v = max(v, dw.logic.evaluate(ast.args{i}, names, values));
        end
    case 'xor'
        v = double(xor(dw.logic.evaluate(ast.args{1}, names, values), dw.logic.evaluate(ast.args{2}, names, values)));
end
end
