%% Section 5.2, Figure 4
% Bisection versus Newton--bisection for the minimization of Lambda-ES over
% long-only portfolios of the 442 S&P 500 stocks of Bruni et al. (2016), in 26
% rolling windows of 260 weeks shifted by 13 weeks, with the logistic Lambda of
% eq. (logistic): Lambda(2%) = 0.99, Lambda(4%) = 0.90. Both methods start from the
% bracket [psi(0), psi(1)] and stop as soon as |psi(Lambda(x)) - x| <= 1e-6.
%
% Input : data/SP500.xlsx (sheet Assets_Returns)
% Output: results/nb_summary.txt, results/nb_results.mat, results/nb_vs_bisection_2.pdf
% Run from the package root (or via run_all.m). About one minute.

Rall = readmatrix(fullfile('data', 'SP500.xlsx'), 'Sheet', 'Assets_Returns');
W = 260; STEP = 13; TOL = 1e-6;
logit = @(q) log(q / (1 - q));
beta = (logit(0.99) - logit(0.90)) / 0.02;     % 119.9
c = 0.02 + logit(0.99) / beta;                  % 5.83%
Lam  = @(x) 1 ./ (1 + exp(beta * (x - c)));
dLam = @(x) -beta * Lam(x) .* (1 - Lam(x));

starts = 0:STEP:(size(Rall, 1) - W);
K = numel(starts);
res = struct('lo', cell(1, K), 'hi', [], 'n_bis', [], 'n_nb', [], 'v_bis', [], ...
             'v_nb', [], 'vref', [], 'alpha', [], 'n_assets', [], 'path_bis', [], 'path_nb', []);
for k = 1:K
    R = Rall(starts(k) + (1:W), :);
    lo = min(mean(-R, 1));                      % psi(0)
    hi = psi_one(R);                            % psi(1)
    [vb, nb, pb] = bisect_lambda_es(R, Lam, lo, hi, TOL);
    [vn, nn, pn, w] = newton_bisect_lambda_es(R, Lam, dLam, lo, hi, TOL);
    vref = newton_bisect_lambda_es(R, Lam, dLam, lo, hi, 1e-12);   % reference value
    res(k) = struct('lo', lo, 'hi', hi, 'n_bis', nb, 'n_nb', nn, 'v_bis', vb, 'v_nb', vn, ...
                    'vref', vref, 'alpha', Lam(vref), 'n_assets', sum(w > 1e-6), ...
                    'path_bis', pb, 'path_nb', pn);
    fprintf('window %2d  v* = %.3f%%  Lambda(v*) = %.3f  bisection %2d LPs  Newton-bisection %d LPs\n', ...
            k, 100 * vref, Lam(vref), nb, nn);
end
save(fullfile('results', 'nb_results.mat'), 'res', 'beta', 'c');

nbis = [res.n_bis]; nnb = [res.n_nb]; width = [res.hi] - [res.lo];
lines = {sprintf('windows: %d', K), ...
         sprintf('Lambda: beta = %.1f, c = %.2f%%', beta, 100 * c), ...
         sprintf('bracket width: %.3f to %.3f', min(width), max(width)), ...
         sprintf('v*: %.2f%% to %.2f%%, Lambda(v*): %.3f to %.3f', 100 * min([res.vref]), ...
                 100 * max([res.vref]), min([res.alpha]), max([res.alpha])), ...
         sprintf('stocks in optimal portfolio: %d to %d', min([res.n_assets]), max([res.n_assets])), ...
         sprintf('bisection LPs: %d to %d, mean %.1f, total %d', min(nbis), max(nbis), mean(nbis), sum(nbis)), ...
         sprintf('Newton-bisection LPs: %d to %d, mean %.1f, total %d', min(nnb), max(nnb), mean(nnb), sum(nnb)), ...
         sprintf('max |v - v*|: bisection %.1e, Newton-bisection %.1e', ...
                 max(abs([res.v_bis] - [res.vref])), max(abs([res.v_nb] - [res.vref])))};
write_lines(fullfile('results', 'nb_summary.txt'), lines);

% Figure
blue = [0.165 0.471 0.839]; orange = [0.922 0.408 0.204];
fig = figure('Units', 'centimeters', 'Position', [2 2 18.3 6.3], 'Color', 'w');
subplot(1, 2, 1);
plot(1:K, nbis, 'o-', 'Color', blue, 'MarkerFaceColor', blue, 'MarkerSize', 4); hold on
plot(1:K, nnb, 's-', 'Color', orange, 'MarkerFaceColor', orange, 'MarkerSize', 4); hold off
box off; ylim([0 17]); xlim([0 K + 1]);
xlabel('rolling window'); ylabel('number of ES minimizations');
title('(a) Linear programs per window', 'FontWeight', 'normal');
legend({'Bisection', 'Newton-bisection'}, 'Location', 'southwest', 'Box', 'off');
subplot(1, 2, 2);
eb = max(abs(res(1).path_bis - res(1).vref), 1e-13);
en = max(abs(res(1).path_nb - res(1).vref), 1e-13);
semilogy(1:numel(eb), eb, 'o-', 'Color', blue, 'MarkerFaceColor', blue, 'MarkerSize', 4); hold on
semilogy(1:numel(en), en, 's-', 'Color', orange, 'MarkerFaceColor', orange, 'MarkerSize', 4);
semilogy([0.5 numel(eb) + 0.5], [1e-6 1e-6], ':', 'Color', [0.6 0.6 0.6]); hold off
box off; xlim([0.5 numel(eb) + 0.5]);
xlabel('evaluation k'); ylabel('|x_k - v^*|');
title('(b) Error in the first window', 'FontWeight', 'normal');
save_pdf(fig, fullfile('results', 'nb_vs_bisection_2.pdf'));
