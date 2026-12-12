function [state, rec] = step(net, state, levels)
%STEP Advance the simulation by one time step.
%   [state, rec] = dw.sim.step(net, state, levels)
%   levels  logical row, one level per circuit input (signal level, 0/1).
%   rec     .sig        stable signal values after the step
%           .unstable   true if no stable state was reached in 200 delta cycles
%           .unstableSig signals that still changed in the last 8 delta cycles
%           .forbidden  per block: forbidden state (RS without priority, S = R = 1)
%           .count      per block: counter value (NaN for other blocks)
%
%   Model: inputs are applied, then delta cycles run. In each delta cycle all
%   blocks are evaluated simultaneously from the values of the previous
%   delta cycle, so the result does not depend on the block order. A clock
%   edge is a change of the clock pin between two delta cycles; in step
%   k = 0 no edge is detected. Negated inputs are hidden NOT blocks (see
%   dw.sim.compile).
MAX_DELTA = 200;
WATCH = 8;
state.k = state.k + 1;
allowEdge = state.k > 0;

sig = state.sig;
sig(1:net.nIn) = levels ~= 0;
mem = state.mem;
lastIn = state.lastIn;
nB = net.nB;
forbidden = false(1, nB);
stable = false;
moving = false(1, net.nSig);

for delta = 1:MAX_DELTA
    newSig = sig;
    newMem = mem;
    for b = 1:nB
        blk = net.blocks(b);
        in = false(1, numel(blk.inIdx));
        connected = blk.inIdx > 0;
        in(connected) = sig(blk.inIdx(connected));
        [out, newMem{b}, forbidden(b)] = blk.eval(blk.p, mem{b}, in, lastIn{b}, allowEdge);
        newSig(blk.outIdx) = out;
        lastIn{b} = in;
    end
    if isequal(newSig, sig) && isequal(newMem, mem)
        stable = true;
        break
    end
    if delta > MAX_DELTA - WATCH
        moving = moving | (newSig ~= sig);
    end
    sig = newSig;
    mem = newMem;
end

state.sig = sig;
state.mem = mem;
state.lastIn = lastIn;

rec = struct();
rec.sig = sig;
rec.unstable = ~stable;
rec.unstableSig = moving & ~stable;
rec.forbidden = forbidden;
rec.count = nan(1, nB);
for b = 1:nB
    if strcmp(net.blocks(b).category, 'counter')
        rec.count(b) = mem{b};
    end
end
end
