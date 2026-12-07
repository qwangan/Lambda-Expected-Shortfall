function val = psi_one(R)
%PSI_ONE psi(1) = min over long-only fully invested w of max_t (-r_t'w).
[T, N] = size(R);
f   = [zeros(N, 1); 1];
A   = [-sparse(R), -ones(T, 1)];
Aeq = [ones(1, N), 0];
lb  = [zeros(N, 1); -Inf];
opts = optimoptions('linprog', 'Display', 'none');
[~, val, flag] = linprog(f, A, zeros(T, 1), Aeq, 1, lb, [], opts);
assert(flag == 1, 'linprog did not converge');
end
