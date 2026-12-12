function tokens = tokenize(text)
%TOKENIZE Tokens of a switching equation (see dw.logic.parse). pos counts from 0.
text = dw.logic.fromBars(strrep(char(text), char(13), ''));   % A̅ (bar) is NOT as well
words = struct('AND', 'and', 'UND', 'and', 'ET', 'and', 'OR', 'or', 'ODER', 'or', 'OU', 'or', ...
    'NOT', 'not', 'NICHT', 'not', 'NON', 'not', 'XOR', 'xor');
symbols = containers.Map( ...
    {'∧', '&', '*', '·', '⋅', '∨', '|', '+', '¬', '!', '~', '/', '⊕', '^', '''', '’', '(', ')', '=', ';', newline}, ...
    {'and', 'and', 'and', 'and', 'and', 'or', 'or', 'or', 'not', 'not', 'not', 'not', 'xor', 'xor', 'post', 'post', ...
    'lpar', 'rpar', 'eq', 'sep', 'sep'});
tokens = {};
i = 1;
n = numel(text);
while i <= n
    c = text(i);
    if c == ':' && i < n && text(i + 1) == '='
        tokens{end + 1} = struct('t', 'eq', 'pos', i - 1); %#ok<AGROW>
        i = i + 2;
        continue
    end
    if c == ' ' || c == char(9)
        i = i + 1;
        continue
    end
    if isKey(symbols, c)
        tokens{end + 1} = struct('t', symbols(c), 'pos', i - 1); %#ok<AGROW>
        i = i + 1;
        continue
    end
    if isLetter(c)
        j = i + 1;
        while j <= n && isNameChar(text(j))
            j = j + 1;
        end
        word = text(i:j - 1);
        up = upper(word);
        if isvarname(up) && isfield(words, up)
            tokens{end + 1} = struct('t', words.(up), 'pos', i - 1); %#ok<AGROW>
        else
            tokens{end + 1} = struct('t', 'name', 'v', word, 'pos', i - 1); %#ok<AGROW>
        end
        i = j;
        continue
    end
    if c == '0' || c == '1'
        if i < n && isNameChar(text(i + 1))
            dw.logic.fail('logic.errChar', {text(i:i + 1)}, i - 1);
        end
        tokens{end + 1} = struct('t', 'const', 'v', double(c == '1'), 'pos', i - 1); %#ok<AGROW>
        i = i + 1;
        continue
    end
    dw.logic.fail('logic.errChar', {c}, i - 1);
end
end

function tf = isLetter(c)
tf = (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') || c == '_' || any(c == 'ÄÖÜäöüß');
end

function tf = isNameChar(c)
tf = isLetter(c) || (c >= '0' && c <= '9');
end
