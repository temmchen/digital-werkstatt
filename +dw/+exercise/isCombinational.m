function tf = isCombinational(circuit)
%ISCOMBINATIONAL True if the circuit has no memory blocks and no feedback.
net = dw.sim.compile(circuit);
tf = true;
for b = 1:net.nB
    if any(strcmp(net.blocks(b).category, {'flipflop', 'counter'}))
        tf = false;
        return
    end
end
% feedback: depth-first search over "block reads signal of block"
owner = zeros(1, net.nSig);
for b = 1:net.nB
    owner(net.blocks(b).outIdx) = b;
end
state = zeros(1, net.nB);       % 0 new, 1 on stack, 2 done
for b = 1:net.nB
    if state(b) == 0 && visit(b)
        tf = false;
        return
    end
end
    function cyc = visit(v)
        cyc = false;
        state(v) = 1;
        srcs = net.blocks(v).inIdx;
        for u = owner(srcs(srcs > 0))
            if u == 0
                continue
            end
            if state(u) == 1 || (state(u) == 0 && visit(u))
                cyc = true;
                return
            end
        end
        state(v) = 2;
    end
end
