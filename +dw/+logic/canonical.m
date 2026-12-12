function terms = canonical(values, n)
%CANONICAL Minterms of a column as implicants (canonical disjunctive normal form).
values = char(values);
terms = arrayfun(@(m) dec2bin(m, n), find(values == '1') - 1, 'UniformOutput', false);
end
