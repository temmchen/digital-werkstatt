function s = format(ast)
%FORMAT Expression as text with ∧ ∨ ¬ ⊕ and only the brackets that are needed.
s = fmt(ast, 0);
end

function s = fmt(n, need)
switch n.op
    case 'var'
        s = n.name;
    case 'const'
        s = sprintf('%d', n.value);
    case 'not'
        s = ['¬' fmt(n.args{1}, 4)];
    otherwise
        joins = struct('and', ' ∧ ', 'or', ' ∨ ', 'xor', ' ⊕ ');
        inner = prec(n.op) + ~strcmp(n.op, 'xor');
        parts = cellfun(@(a) fmt(a, inner), n.args, 'UniformOutput', false);
        s = strjoin(parts, joins.(n.op));
end
if prec(n.op) < need
    s = ['(' s ')'];
end
end

function p = prec(op)
switch op
    case 'or', p = 1;
    case 'xor', p = 2;
    case 'and', p = 3;
    case 'not', p = 4;
    otherwise, p = 5;
end
end
