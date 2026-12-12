function primes = primeImplicants(values, n)
%PRIMEIMPLICANTS Prime implicants (strings over '0', '1', '-') of a column with
%   one character per row: '0', '1' or 'x' (don't care). Sorted.
current = {};
for m = 0:2 ^ n - 1
    if values(m + 1) == '1' || values(m + 1) == 'x'
        current{end + 1} = bitsOf(m, n); %#ok<AGROW>
    end
end
primes = {};
while ~isempty(current)
    list = sort(unique(current));
    used = false(1, numel(list));
    next = {};
    for a = 1:numel(list)
        for b = a + 1:numel(list)
            x = list{a};
            y = list{b};
            d = find(x ~= y);
            if numel(d) == 1 && x(d) ~= '-' && y(d) ~= '-'
                x(d) = '-';
                next{end + 1} = x; %#ok<AGROW>
                used([a b]) = true;
            end
        end
    end
    primes = [primes, list(~used)]; %#ok<AGROW>
    current = next;
end
primes = sort(unique(primes));
end

function s = bitsOf(m, n)
s = dec2bin(m, n);
if n == 0, s = ''; end
end
