function [v, nlp, path, w] = newton_bisect_lambda_es(R, Lam, dLam, lo, hi, tol)
%NEWTON_BISECT_LAMBDA_ES Safeguarded Newton--bisection for the zero of
%   g(x) = psi(Lambda(x)) - x on [lo, hi], started at the midpoint, with
%   g'(x) = psi'(Lambda(x)) Lambda'(x) - 1 and the stopping rule |g(x)| <= tol.
%   The Newton step is taken if it falls inside the current bracket, the
%   midpoint otherwise. Returns v*, the number of ES linear programs, the
%   evaluation points and the optimal portfolio.
x = 0.5 * (lo + hi); nlp = 0; path = [];
while true
    [p, dp, w] = es_min(R, Lam(x));
    gx = p - x; dg = dp * dLam(x) - 1;
    nlp = nlp + 1; path(end + 1) = x; %#ok<AGROW>
    if abs(gx) <= tol, v = x; return; end
    if gx > 0, lo = x; else, hi = x; end
    if hi - lo <= 2 * tol, v = 0.5 * (lo + hi); return; end
    xn = x - gx / dg;
    if xn > lo && xn < hi, x = xn; else, x = 0.5 * (lo + hi); end
end
end
