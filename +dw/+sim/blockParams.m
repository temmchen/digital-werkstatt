function p = blockParams(def, block)
%BLOCKPARAMS Parameter struct of one block: file values, else defaults, range-checked.
p = struct();
for i = 1:numel(def.params)
    spec = def.params(i);
    value = spec.default;
    if isfield(block, spec.name) && ~isempty(block.(spec.name))
        value = block.(spec.name);
    end
    switch spec.kind
        case {'int', 'optint'}
            if ~isempty(value)
                value = round(double(value(1)));
                value = min(max(value, spec.min), spec.max);
            end
        case 'enum'
            value = char(value);
            if ~any(strcmp(value, spec.choices))
                error('dw:sim:badParameter', 'Block %s: invalid value "%s" for parameter %s.', ...
                    block.id, value, spec.name);
            end
        case 'pins'
            value = unique(round(double(value(:).')));
    end
    p.(spec.name) = value;
end
if isfield(def, 'normalize')
    p = def.normalize(p);
end
end
