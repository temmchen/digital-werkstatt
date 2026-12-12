function str = expression(circuit, outputId)
%EXPRESSION Logic equation of one output of a combinational circuit, e.g. '(A ∧ B) ∨ ¬C'.
%   Returns '' if the circuit is not combinational.
str = '';
if ~dw.exercise.isCombinational(circuit)
    return
end
net = dw.sim.compile(circuit);
j = find(cellfun(@(s) strcmp(s.id, outputId), net.circuit.outputs), 1);
if isempty(j) || net.outSrc(j) == 0
    return
end
owner = zeros(1, net.nSig);
for b = 1:net.nB
    owner(net.blocks(b).outIdx) = b;
end
reg = dw.sim.registry();
str = build(net.outSrc(j));

    function [s, compound] = build(sig)
        compound = false;
        if sig == 0
            s = '0';
        elseif sig <= net.nIn
            s = net.inputs{sig}.name;
        else
            blk = net.blocks(owner(sig));
            n = numel(blk.inIdx);
            parts = cell(1, n);
            for i = 1:n
                [part, inner] = build(blk.inIdx(i));
                if inner
                    part = ['(' part ')']; %#ok<AGROW>
                end
                parts{i} = part;
            end
            if strcmp(blk.type, 'not')
                s = ['¬' parts{1}];
            else
                s = reg.(blk.type).expression(blk.p, parts);
                compound = n > 1;
            end
        end
    end
end
