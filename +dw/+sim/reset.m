function state = reset(net)
%RESET Initial simulation state: all signals 0, memories 0, counters at their start value.
%   The first call of dw.sim.step afterwards is step k = 0 (settling, no edges).
state = struct();
state.k = -1;
state.sig = false(1, net.nSig);
state.mem = cell(1, net.nB);
state.lastIn = cell(1, net.nB);
for b = 1:net.nB
    state.mem{b} = net.blocks(b).init(net.blocks(b).p);
    state.lastIn{b} = false(1, numel(net.blocks(b).inIdx));
end
end
