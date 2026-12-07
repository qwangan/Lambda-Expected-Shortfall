function [v, nlp, path] = bisect_lambda_es(R, Lam, lo, hi, tol)
%BISECT_LAMBDA_ES Bisection for the minimal Lambda-ES v*, the zero of
%   g(x) = psi(Lambda(x)) - x on the bracket [lo, hi], with the stopping rule
%   |g(x)| <= tol. Returns v*, the number of ES linear programs and the
%   evaluation points.
nlp = 0; path = []; v = NaN;
while hi - lo > 2 * tol
    m = 0.5 * (lo + hi);
    gm = es_min(R, Lam(m)) - m;
    nlp = nlp + 1; path(end + 1) = m; %#ok<AGROW>
    if abs(gm) <= tol, v = m; break; end
    if gm > 0, lo = m; else, hi = m; end
end
if isnan(v), v = 0.5 * (lo + hi); end
end
