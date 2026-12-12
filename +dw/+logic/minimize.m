function terms = minimize(values, n)
%MINIMIZE Smallest sum of products (Quine–McCluskey), same result as logic.js.
%   values  one character per row: '0', '1' or 'x' (don't care)
%   terms   implicants over '0', '1', '-', in written order (A before ¬A before no A)
%   Exact cover: fewest terms, then fewest literals; very large tables fall back
%   to a greedy choice after 50000 tried combinations.
values = char(values);
minterms = find(values == '1') - 1;
terms = {};
if isempty(minterms), return, end
if n == 0, terms = {''}; return, end
primes = dw.logic.primeImplicants(values, n);
keep = cellfun(@(p) any(arrayfun(@(m) covers(p, m, n), minterms)), primes);
primes = primes(keep);
chosen = {};
for m = minterms
    hit = primes(cellfun(@(p) covers(p, m, n), primes));
    if numel(hit) == 1 && ~any(strcmp(chosen, hit{1}))
        chosen{end + 1} = hit{1}; %#ok<AGROW>
    end
end
remaining = minterms(~arrayfun(@(m) anyCovers(chosen, m, n), minterms));
if ~isempty(remaining)
    cand = primes(cellfun(@(p) ~any(strcmp(chosen, p)) && any(arrayfun(@(m) covers(p, m, n), remaining)), primes));
    best = [];
    bestLit = Inf;
    tested = 0;
    LIMIT = 50000;
    size = 1;
    while size <= numel(cand) && isempty(best) && tested <= LIMIT
        idx = 1:size;
        while true
            tested = tested + 1;
            if tested > LIMIT, break, end
            set = cand(idx);
            if all(arrayfun(@(m) anyCovers(set, m, n), remaining))
                lit = sum(cellfun(@literals, set));
                if isempty(best) || lit < bestLit
                    best = set;
                    bestLit = lit;
                end
            end
            k = size;
            while k >= 1 && idx(k) == numel(cand) - size + k
                k = k - 1;
            end
            if k < 1, break, end
            idx(k) = idx(k) + 1;
            idx(k + 1:size) = idx(k) + (1:size - k);
        end
        size = size + 1;
    end
    if ~isempty(best)
        chosen = [chosen, best];
    else
        while ~isempty(remaining)
            pick = '';
            gain = -1;
            for c = 1:numel(cand)
                p = cand{c};
                if any(strcmp(chosen, p)), continue, end
                g = sum(arrayfun(@(m) covers(p, m, n), remaining));
                if g > gain || (g == gain && literals(p) < literals(pick))
                    pick = p;
                    gain = g;
                end
            end
            chosen{end + 1} = pick; %#ok<AGROW>
            remaining = remaining(~arrayfun(@(m) covers(pick, m, n), remaining));
        end
    end
end
terms = fliplr(sort(chosen));
end

function tf = covers(imp, m, n)
bits = dec2bin(m, n);
tf = all(imp == '-' | imp == bits);
end

function tf = anyCovers(list, m, n)
tf = any(cellfun(@(p) covers(p, m, n), list));
end

function k = literals(imp)
k = sum(imp ~= '-');
end
