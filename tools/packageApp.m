function files = packageApp(outFolder)
%PACKAGEAPP Build the MATLAB app as files for download.
%   files = packageApp            writes into dist/ next to this folder
%   dist/DigitalWerkstatt.mltbx   toolbox: double-click (MATLAB) or open in the Files
%                                 panel (MATLAB Online) to install
%   dist/DigitalWerkstatt.zip     plain folder: unzip, then DigitalWerkstatt
%   The names carry no version, so the download links of the latest GitHub release
%   (releases/latest/download/...) stay the same; the version is inside the toolbox.
%   Only what the app needs is packed: no web version, no tests, no build files.
root = fileparts(fileparts(mfilename('fullpath')));
if nargin < 1, outFolder = fullfile(root, 'dist'); end
info = jsondecode(fileread(fullfile(root, 'shared', 'version.json')));
if ~isfolder(outFolder), mkdir(outFolder); end

stage = fullfile(tempname, 'DigitalWerkstatt');
mkdir(stage);
cleanup = onCleanup(@() rmdir(fileparts(stage), 's'));
items = {'DigitalWerkstatt.m', '+dw', 'shared', 'config', 'examples', ...
    fullfile('docs', 'de'), fullfile('docs', 'fr'), fullfile('docs', 'img'), ...
    'README.md', 'README.de.md', 'README.fr.md', 'CHANGELOG.md', 'LICENSE', 'LICENSE-CONTENT.md'};
for i = 1:numel(items)
    src = fullfile(root, items{i});
    dst = fullfile(stage, items{i});
    if isfolder(src)
        mkdir(fileparts(dst));
        copyfile(src, dst);
    else
        copyfile(src, dst);
    end
end
% leftovers that must not travel
junk = [dir(fullfile(stage, '**', '*.asv')); dir(fullfile(stage, '**', '.DS_Store')); ...
    dir(fullfile(stage, 'examples', '**', '*.pdf'))];
for i = 1:numel(junk)
    delete(fullfile(junk(i).folder, junk(i).name));
end

base = 'DigitalWerkstatt';
zipFile = fullfile(outFolder, [base '.zip']);
if isfile(zipFile), delete(zipFile); end
zip(zipFile, 'DigitalWerkstatt', fileparts(stage));

tbxFile = fullfile(outFolder, [base '.mltbx']);
if isfile(tbxFile), delete(tbxFile); end
opts = matlab.addons.toolbox.ToolboxOptions(stage, 'b7c2e3d4-5f60-4a1b-9c2d-3e4f5a6b7c80');
opts.ToolboxName = 'Digital-Werkstatt';
opts.ToolboxVersion = info.version;
opts.Summary = 'Digitaltechnik: Gatter, Flipflops, Zähler, Schaltfunktionen und Zeitablaufdiagramm (DE/FR).';
opts.Description = ['Lernprogramm Digitaltechnik mit Werkbank, Schaltfunktion (Gleichung oder ' ...
    'Wahrheitstabelle, Animation durch die Tabelle), Schaltungs-Werkstatt, 34 Übungen und ' ...
    'PDF-Export. Start: DigitalWerkstatt'];
opts.MinimumMatlabRelease = 'R2023b';
opts.ToolboxMatlabPath = {stage};
opts.OutputFile = tbxFile;
matlab.addons.toolbox.packageToolbox(opts);
files = {tbxFile, zipFile};
fprintf('%s\n', files{:});
end
