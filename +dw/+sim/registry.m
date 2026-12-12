function reg = registry(refresh)
%REGISTRY All block definitions, keyed by type name.
%   Every function file in +dw/+blocks returns one definition struct
%   (type, category, symbol, params, pins, init, eval). Adding a block type
%   means adding one file there - nothing else has to be changed.
persistent cache
if nargin < 1
    refresh = false;
end
if isempty(cache) || refresh
    folder = fullfile(dw.root(), '+dw', '+blocks');
    files = dir(fullfile(folder, '*.m'));
    names = sort({files.name});
    cache = struct();
    for i = 1:numel(names)
        [~, name] = fileparts(names{i});
        def = feval(['dw.blocks.' name]);
        cache.(def.type) = def;
    end
end
reg = cache;
end
