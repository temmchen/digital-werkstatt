function barTexts(ax)
%BARTEXTS Show NOT as a bar (¬Q -> Q̄) in all plain text objects of an axes.
t = findall(ax, 'Type', 'text');
for i = 1:numel(t)
    s = t(i).String;
    if ischar(s) && any(s == '¬') && strcmp(t(i).Interpreter, 'none')
        t(i).String = dw.logic.toUnicode(s);
    end
end
end
