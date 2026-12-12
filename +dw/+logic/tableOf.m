function tt = tableOf(inputs, equations)
%TABLEOF Truth table of equations: tt.inputs, tt.outputs (names), tt.in, tt.out
%   (rows in binary order, the first input is the most significant bit).
n = numel(inputs);
rows = 2 ^ n;
tt = struct('inputs', {inputs}, 'outputs', {{equations.name}}, 'in', zeros(rows, n), 'out', zeros(rows, numel(equations)));
for r = 0:rows - 1
    bits = bitget(r, n:-1:1);
    if n == 0, bits = zeros(1, 0); end
    tt.in(r + 1, :) = bits;
    for e = 1:numel(equations)
        tt.out(r + 1, e) = dw.logic.evaluate(equations(e).ast, inputs, bits);
    end
end
end
