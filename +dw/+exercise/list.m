function items = list()
%LIST All exercises in shared/exercises, sorted by id (1.1, 1.2, ..., 5.4).
folder = fullfile(dw.root(), 'shared', 'exercises');
files = dir(fullfile(folder, '*.json'));
items = struct('id', {}, 'level', {}, 'type', {}, 'title', {}, 'file', {});
keys = zeros(0, 1);
for i = 1:numel(files)
    data = jsondecode(fileread(fullfile(folder, files(i).name)));
    items(end + 1) = struct('id', data.id, 'level', data.level, 'type', data.type, ...
        'title', data.title, 'file', fullfile(folder, files(i).name)); %#ok<AGROW>
    parts = sscanf(data.id, '%d.%d');
    keys(end + 1, 1) = parts(1) * 100 + parts(2); %#ok<AGROW>
end
[~, order] = sort(keys);
items = items(order);
end
