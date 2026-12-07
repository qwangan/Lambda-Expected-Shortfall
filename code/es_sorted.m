function v = es_sorted(s, cs, a)
%ES_SORTED Empirical ES at level a of the sorted sample s (column vector),
%   with cs(j) = sum(s(j:end)) and cs(end) = 0. Equally likely observations.
n = numel(s);
k = max(ceil(n * a), 1);
v = ((k / n - a) * s(k) + cs(k + 1) / n) / (1 - a);
end
