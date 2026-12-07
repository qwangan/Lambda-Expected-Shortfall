function [val, dpsi, w] = es_min(R, alpha)
%ES_MIN Minimal ES curve psi(alpha) = min ES_alpha(-w'R) over long-only, fully
%   invested portfolios w, for a T x N matrix R of equally likely return scenarios,
%   solved as the linear program of Rockafellar and Uryasev (2002).
%   Returns psi(alpha), the derivative (psi(alpha) - VaR_alpha(-R*w))/(1-alpha)
%   of Proposition EC.3(iii), computed at the minimizer w, and w.
%   Requires the Optimization Toolbox (linprog).
[T, N] = size(R);
% variables x = (w[N], a, u[T]):  -R*w - a - u <= 0,  sum(w) = 1,  w >= 0, u >= 0
f   = [zeros(N, 1); 1; ones(T, 1) / ((1 - alpha) * T)];
A   = [-sparse(R), -ones(T, 1), -speye(T)];
b   = zeros(T, 1);
Aeq = [ones(1, N), zeros(1, 1 + T)];
lb  = [zeros(N, 1); -Inf; zeros(T, 1)];
opts = optimoptions('linprog', 'Display', 'none');
[x, val, flag] = linprog(f, A, b, Aeq, 1, lb, [], opts);
assert(flag == 1, 'linprog did not converge');
w = x(1:N);
L = sort(-R * w);
k = max(ceil(alpha * T - 1e-12), 1);
dpsi = (val - L(k)) / (1 - alpha);
end
