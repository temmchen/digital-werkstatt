function cfg = config()
%CONFIG Settings from config/dw-config.json (school, logo, accent colour, default language).
cfg = struct('school', '', 'logo', '', 'accentColor', '#8E1B6B', 'defaultLanguage', 'de');
file = fullfile(dw.root(), 'config', 'dw-config.json');
if isfile(file)
    data = jsondecode(fileread(file));
    names = fieldnames(data);
    for i = 1:numel(names)
        cfg.(names{i}) = data.(names{i});
    end
end
hex = char(cfg.accentColor);
cfg.accent = [hex2dec(hex(2:3)), hex2dec(hex(4:5)), hex2dec(hex(6:7))] / 255;
end
