function varargout = DigitalWerkstatt(varargin)
%DIGITALWERKSTATT Start the Digital-Werkstatt app (digital logic workbench).
%   DigitalWerkstatt            opens the app
%   app = DigitalWerkstatt      returns the app object (dw.ui.App)
%   DigitalWerkstatt('Visible', false, 'Language', 'fr')
%
%   The function adds its own folder to the path; nothing else is needed.
addpath(fileparts(mfilename('fullpath')));
app = dw.ui.App(varargin{:});
if nargout > 0
    varargout{1} = app;
end
end
