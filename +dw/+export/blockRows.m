function rows = blockRows(circuit, tr)
%BLOCKROWS Rows of the block list: id, type name, parameters in words.
circuit = dw.io.normalizeCircuit(circuit);
reg = dw.sim.registry();
rows = cell(0, 3);
for i = 1:numel(circuit.inputs)
    in = circuit.inputs{i};
    detail = tr.t(['inputType.' in.type]);
    if strcmp(in.type, 'clock')
        period = 2;
        high = 1;
        if isfield(in, 'period') && ~isempty(in.period), period = in.period; end
        if isfield(in, 'high') && ~isempty(in.high), high = in.high; end
        period = max(2, round(period));
        high = min(max(1, round(high)), period - 1);      % as in the simulation
        detail = sprintf('%s%s%s %d, %s%s%d', detail, tr.t('param.colon'), tr.t('param.period'), period, ...
            tr.t('param.high'), tr.t('param.colon'), high);
    elseif strcmp(in.type, 'const')
        detail = sprintf('%s %d', detail, isfield(in, 'value') && ~isempty(in.value) && in.value ~= 0);
    end
    rows(end + 1, :) = {in.id, in.name, detail}; %#ok<AGROW>
end
for b = 1:numel(circuit.blocks)
    blk = circuit.blocks{b};
    def = reg.(blk.type);
    p = dw.sim.blockParams(def, blk);
    parts = {};
    switch def.category
        case 'gate'
            if isfield(p, 'inputs')
                parts{end + 1} = sprintf('%d %s', p.inputs, tr.t('param.inputs')); %#ok<AGROW>
                if ~isempty(p.negated)
                    parts{end + 1} = sprintf('%s%s%s', tr.t('param.negated'), tr.t('param.colon'), ...
                        strjoin(arrayfun(@(n) sprintf('%d', n), p.negated, 'UniformOutput', false), ', ')); %#ok<AGROW>
                end
            end
        case 'flipflop'
            parts{end + 1} = tr.t(['param.priority_' p.priority]); %#ok<AGROW>
        case 'counter'
            parts = {tr.t('param.bitsValue', p.bits), ...
                sprintf('%s%s%s', tr.t('param.edge'), tr.t('param.colon'), tr.t(['param.edge_' p.edge])), ...
                sprintf('%s %d', tr.t('param.start'), p.start), ...
                sprintf('%s %d', tr.t('param.modulo'), p.modulo)};
            if ~isempty(p.threshold)
                parts{end + 1} = sprintf('%s %d', tr.t('param.threshold'), p.threshold);
            end
    end
    if isempty(parts)
        parts = {tr.t('param.none')};
    end
    rows(end + 1, :) = {blk.id, tr.t(['block.' blk.type]), strjoin(parts, ', ')}; %#ok<AGROW>
end
for i = 1:numel(circuit.outputs)
    out = circuit.outputs{i};
    rows(end + 1, :) = {out.id, out.name, tr.t('param.lamp')}; %#ok<AGROW>
end
end
