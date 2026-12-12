function order = rowOrder(n, kind)
%ROWORDER Rows (0-based) for running through a table: 'binary' or 'gray' (one input changes per step).
if nargin < 2, kind = 'binary'; end
order = 0:2 ^ n - 1;
if strcmp(kind, 'gray')
    order = bitxor(order, bitshift(order, -1));
end
end
