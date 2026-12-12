function dumpGeometry(file)
%DUMPGEOMETRY Write the wire geometry of every reference case and exercise to JSON.
%   Used by web/test/route.test.mjs to check that MATLAB and the web route identically.
root = dw.root();
out = struct('name', {}, 'wires', {}, 'dots', {});
files = [dir(fullfile(root, 'shared', 'reference', '*.json')); dir(fullfile(root, 'shared', 'exercises', '*.json'))];
for i = 1:numel(files)
    data = jsondecode(fileread(fullfile(files(i).folder, files(i).name)));
    circuits = {data.circuit};
    names = {files(i).name};
    if isfield(data, 'task') && isfield(data.task, 'faulty') && ~isempty(data.task.faulty)
        circuits{end + 1} = data.task.faulty; %#ok<AGROW>
        names{end + 1} = [files(i).name ':faulty']; %#ok<AGROW>
    end
    for j = 1:numel(circuits)
        geo = dw.draw.layout(circuits{j});
        out(end + 1) = struct('name', names{j}, 'wires', {cellfun(@(p) p, geo.wires, 'UniformOutput', false)}, ...
            'dots', geo.dots); %#ok<AGROW>
    end
end
fid = fopen(file, 'w');
fwrite(fid, jsonencode(out));
fclose(fid);
end
