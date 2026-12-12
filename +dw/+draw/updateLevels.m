function updateLevels(geo, net, sig, counts, levelNames)
%UPDATELEVELS Show signal levels in a drawn circuit without redrawing it.
%   Wires with level 1 become thick and coloured and carry the level name;
%   lamps and input terminals are filled; counters show their value.
%   sig = [] switches the display off (edit mode).
h = geo.handles;
st = geo.style;
live = ~isempty(sig);
wires = dw.io.asCells(geo.circuit.wires);
for w = 1:numel(h.wire)
    if ~isvalid(h.wire(w))
        continue
    end
    on = live && isKey(net.index, wires{w}.from) && sig(net.index(wires{w}.from));
    if on
        set(h.wire(w), 'LineWidth', st.LineWidth * 3, 'Color', st.Accent);
    else
        set(h.wire(w), 'LineWidth', st.LineWidth, 'Color', st.Color);
    end
end
for i = 1:numel(h.level)
    str = '';
    if live && isKey(net.index, h.levelSource{i})
        str = levelNames(sig(net.index(h.levelSource{i})) + 1);
    end
    h.level(i).String = str;
end
outIds = cellfun(@(s) s.id, net.circuit.outputs, 'UniformOutput', false);
for i = 1:numel(h.lamp)
    j = find(strcmp(outIds, h.lampId{i}), 1);
    on = live && ~isempty(j) && net.outSrc(j) > 0 && sig(net.outSrc(j));
    if on
        h.lamp(i).FaceColor = [1 0.85 0.2];
    else
        h.lamp(i).FaceColor = [1 1 1];
    end
end
for i = 1:numel(h.inputBox)
    on = live && isKey(net.index, h.inputId{i}) && sig(net.index(h.inputId{i}));
    if on
        h.inputBox(i).FaceColor = [0.80 0.90 1];
    else
        h.inputBox(i).FaceColor = [1 1 1];
    end
end
ids = {net.blocks.id};
for i = 1:numel(h.count)
    str = '';
    b = find(strcmp(ids, h.countBlock{i}), 1);
    if live && ~isempty(b) && ~isnan(counts(b))
        str = sprintf('%d', counts(b));
    end
    h.count(i).String = str;
end
end
