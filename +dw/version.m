function info = version()
%VERSION Project name, version and file format from shared/version.json.
persistent cache
if isempty(cache)
    cache = jsondecode(fileread(fullfile(dw.root(), 'shared', 'version.json')));
end
info = cache;
end
