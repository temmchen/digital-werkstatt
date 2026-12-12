function [inputs, equations] = parse(text)
%PARSE Switching equations to expression trees (same rules as web/js/core/logic.js).
%   [inputs, equations] = dw.logic.parse('Q = A ∧ ¬B ∨ C')
%   inputs     names in natural order (A, B, C … S1, S2, S10)
%   equations  struct array: name, ast
%   One equation per line or separated by ";". Operators: NOT ¬ ! ~ / or A',
%   AND ∧ & * ·, XOR ⊕ ^, OR ∨ | +, also the words AND/UND/ET, OR/ODER/OU,
%   NOT/NICHT/NON, XOR. Precedence: NOT, AND, XOR, OR. Constants 0 and 1.
%   Errors are thrown as dw:logic:error; dw.logic.errorInfo reads key, args, pos.
if nargin < 1 || isempty(text), text = ''; end
text = char(text);
tokens = dw.logic.tokenize(text);
statements = {};
cur = {};
for i = 1:numel(tokens)
    if strcmp(tokens{i}.t, 'sep')
        if ~isempty(cur), statements{end + 1} = cur; end %#ok<AGROW>
        cur = {};
    else
        cur{end + 1} = tokens{i}; %#ok<AGROW>
    end
end
if ~isempty(cur), statements{end + 1} = cur; end
if isempty(statements)
    dw.logic.fail('logic.errEmpty', {}, -1);
end
equations = struct('name', {}, 'ast', {});
for s = 1:numel(statements)
    [name, ast] = statement(statements{s}, text);
    equations(end + 1) = struct('name', name, 'ast', ast); %#ok<AGROW>
end
names = {};
for e = 1:numel(equations)
    names = [names, variables(equations(e).ast)]; %#ok<AGROW>
end
names = unique(names, 'stable');
inputs = reshape(dw.logic.sortNames(names), 1, []);
if numel(inputs) > dw.logic.MAX_INPUTS
    dw.logic.fail('logic.errInputs', {dw.logic.MAX_INPUTS, numel(inputs)}, -1);
end
% unnamed outputs: Q for a single equation, else Q1, Q2 … (names in use are skipped)
taken = {equations(~cellfun(@isempty, {equations.name})).name};
auto = 0;
for e = 1:numel(equations)
    if ~isempty(equations(e).name), continue, end
    if numel(equations) == 1
        equations(e).name = 'Q';
        continue
    end
    auto = auto + 1;
    while any(strcmp(taken, sprintf('Q%d', auto)))
        auto = auto + 1;
    end
    equations(e).name = sprintf('Q%d', auto);
    taken{end + 1} = equations(e).name; %#ok<AGROW>
end
seen = {};
for e = 1:numel(equations)
    if any(strcmp(names, equations(e).name)) || any(strcmp(seen, equations(e).name))
        dw.logic.fail('logic.errName', {equations(e).name}, -1);
    end
    seen{end + 1} = equations(e).name; %#ok<AGROW>
end
end

function [name, ast] = statement(tokens, text)
p = 1;
name = '';
if numel(tokens) >= 2 && strcmp(tokens{1}.t, 'name') && strcmp(tokens{2}.t, 'eq')
    name = tokens{1}.v;
    p = 3;
end
if p > numel(tokens)
    dw.logic.fail('logic.errEnd', {}, numel(text));
end
[ast, p] = orExpr(p);
if p <= numel(tokens)
    failAt(p, 'logic.errToken');
end

    function tok = peek(q)
        if q <= numel(tokens), tok = tokens{q}; else, tok = []; end
    end

    function failAt(q, key)
        tok = peek(q);
        if isempty(tok)
            dw.logic.fail('logic.errEnd', {}, numel(text));
        end
        len = 1;
        if isfield(tok, 'v') && ischar(tok.v), len = numel(tok.v); end
        last = min(numel(text), tok.pos + len);
        dw.logic.fail(key, {text(tok.pos + 1:last)}, tok.pos);
    end

    function [node, q] = primary(q)
        tok = peek(q);
        if isempty(tok)
            dw.logic.fail('logic.errEnd', {}, numel(text));
        end
        if strcmp(tok.t, 'not')
            [inner, q] = primary(q + 1);
            node = dw.logic.node('not', {inner});
            return
        end
        switch tok.t
            case 'name'
                node = dw.logic.node('var', tok.v);
                q = q + 1;
            case 'const'
                node = dw.logic.node('const', tok.v);
                q = q + 1;
            case 'lpar'
                [node, q] = orExpr(q + 1);
                nxt = peek(q);
                if isempty(nxt)
                    dw.logic.fail('logic.errParen', {}, numel(text));
                elseif ~strcmp(nxt.t, 'rpar')
                    failAt(q, 'logic.errParen');
                end
                q = q + 1;
            otherwise
                failAt(q, 'logic.errToken');
        end
        while ~isempty(peek(q)) && strcmp(peek(q).t, 'post')
            q = q + 1;
            node = dw.logic.node('not', {node});
        end
    end

    function [node, q] = andExpr(q)
        [a, q] = primary(q);
        args = {a};
        while ~isempty(peek(q)) && strcmp(peek(q).t, 'and')
            [a, q] = primary(q + 1);
            args{end + 1} = a; %#ok<AGROW>
        end
        node = dw.logic.nary('and', args);
    end

    function [node, q] = xorExpr(q)
        [node, q] = andExpr(q);
        while ~isempty(peek(q)) && strcmp(peek(q).t, 'xor')
            [b, q] = andExpr(q + 1);
            node = dw.logic.node('xor', {node, b});
        end
    end

    function [node, q] = orExpr(q)
        [a, q] = xorExpr(q);
        args = {a};
        while ~isempty(peek(q)) && strcmp(peek(q).t, 'or')
            [a, q] = xorExpr(q + 1);
            args{end + 1} = a; %#ok<AGROW>
        end
        node = dw.logic.nary('or', args);
    end
end

function names = variables(ast)
if strcmp(ast.op, 'var')
    names = {ast.name};
    return
end
names = {};
for i = 1:numel(ast.args)
    names = [names, variables(ast.args{i})]; %#ok<AGROW>
end
end
