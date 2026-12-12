function folder = root()
%ROOT Absolute path of the app folder (the folder that contains +dw).
folder = fileparts(fileparts(mfilename('fullpath')));
end
