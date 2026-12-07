function v = es_lambda_emp(x, Lam)
%ES_LAMBDA_EMP Lambda-ES of an equally weighted scenario vector x, computed by
%   bisection as the crossing of z -> ES_{Lambda(z)}(x) with the identity.
lo = mean(x); hi = max(x);
for it = 1:200
    mid = 0.5 * (lo + hi);
    if es_emp(x, Lam(mid)) > mid, lo = mid; else, hi = mid; end
end
v = 0.5 * (lo + hi);
end
