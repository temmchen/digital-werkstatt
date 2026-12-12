function name = barFont()
%BARFONT Monospaced font that draws a combining bar (A̅) over the letter in input fields.
%   "Monospaced" (Courier) puts it beside the letter; Menlo (Mac) and Consolas (Windows)
%   draw it correctly. MATLAB Online uses Consolas (school computers run Windows).
if ismac && ~isOnline()
    name = 'Menlo';
elseif ispc || isOnline()
    name = 'Consolas';
else
    name = 'DejaVu Sans Mono';
end
end

function tf = isOnline()
tf = false;
try
    tf = matlab.internal.environment.context.isMATLABOnline;
catch
end
end
