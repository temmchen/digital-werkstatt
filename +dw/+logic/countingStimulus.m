function stim = countingStimulus(n, kind)
%COUNTINGSTIMULUS Patterns I1 … In that run through all rows of a truth table.
if nargin < 2, kind = 'binary'; end
order = dw.logic.rowOrder(n, kind);
stim = struct();
for i = 1:n
    stim.(sprintf('I%d', i)) = char('0' + bitget(order, n - i + 1));
end
end
