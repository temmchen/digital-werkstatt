function n = nary(op, args)
%NARY AND/OR node with flattened operands (A ∧ (B ∧ C) has three operands).
flat = {};
for i = 1:numel(args)
    if strcmp(args{i}.op, op)
        flat = [flat, args{i}.args]; %#ok<AGROW>
    else
        flat{end + 1} = args{i}; %#ok<AGROW>
    end
end
if numel(flat) == 1
    n = flat{1};
else
    n = dw.logic.node(op, flat);
end
end
