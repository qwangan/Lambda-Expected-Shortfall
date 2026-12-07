function v = es_emp(x, alpha)
%ES_EMP Empirical ES at level alpha of an equally weighted scenario vector x.
xs = sort(x(:));
m = numel(xs);
k = alpha * m;
j = floor(k);
w = zeros(m, 1);
w(j + 2:end) = 1;
if j < m, w(j + 1) = (j + 1) - k; end
v = sum(w .* xs) / (m * (1 - alpha));
end
