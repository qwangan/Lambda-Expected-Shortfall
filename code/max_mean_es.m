function [m, w] = max_mean_es(R, alpha, ell)
%MAX_MEAN_ES Maximal expected return of a long-only, fully invested portfolio
%   subject to ES_alpha(-w'R) <= ell (Rockafellar and Uryasev, 2002; Krokhmal et
%   al., 2002), for a T x N matrix R of equally likely return scenarios.
[T, N] = size(R);
f   = [-mean(R, 1)'; 0; zeros(T, 1)];
A   = [-sparse(R), -ones(T, 1), -speye(T);
       zeros(1, N), 1, ones(1, T) / ((1 - alpha) * T)];
b   = [zeros(T, 1); ell];
Aeq = [ones(1, N), zeros(1, 1 + T)];
lb  = [zeros(N, 1); -Inf; zeros(T, 1)];
opts = optimoptions('linprog', 'Display', 'none');
[x, val, flag] = linprog(f, A, b, Aeq, 1, lb, [], opts);
assert(flag == 1, 'linprog did not converge');
m = -val;
w = x(1:N);
end
