function tf = isNameChar(c)
%ISNAMECHAR Letter, digit, "_" or the combining bar (characters of a signal name).
tf = isletter(c) || (c >= '0' && c <= '9') || c == '_' || c == char(773);
end
