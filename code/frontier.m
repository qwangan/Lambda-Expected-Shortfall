%% Section 5.1, Figure 3
% Mean--Lambda-ES frontier versus mean--ES frontiers at fixed levels, for long-only
% portfolios of the 442 S&P 500 stocks of Bruni et al. (2016), in the first rolling
% window of 260 weeks, with the logistic Lambda of eq. (logistic). By Proposition 4,
% max{mean : ES_Lambda <= ell} is the mean--ES problem at level Lambda(ell), that is,
% one linear program per budget ell.
%
% Input : data/SP500.xlsx (sheet Assets_Returns)
% Output: results/frontier_summary.txt, results/frontier_w0.mat,
%         results/frontier_lambda_es_w0.pdf
% Run from the package root (or via run_all.m). About one minute.

Rall = readmatrix(fullfile('data', 'SP500.xlsx'), 'Sheet', 'Assets_Returns');
R = Rall(1:260, :);
L = -R;                                          % losses
rbar = mean(R, 1);
beta = (log(99) - log(9)) / 0.02;
c = 0.02 + log(99) / beta;
Lam = @(x) 1 ./ (1 + exp(beta * (x - c)));
Laminv = @(a) c + log((1 - a) / a) / beta;
nstocks = @(w) sum(w > 1e-6);

% smallest feasible budget: v* = min Lambda-ES (bisection on psi(Lambda(x)) - x)
lo = min(mean(L, 1)); hi = psi_one(R);
while hi - lo > 1e-8
    mid = 0.5 * (lo + hi);
    if es_min(R, Lam(mid)) > mid, lo = mid; else, hi = mid; end
end
vstar = hi;

% Lambda-ES frontier, from v* to the budget at which the best stock is feasible alone
[~, best] = max(rbar);
ellL = linspace(vstar, es_lambda_emp(L(:, best), Lam), 80);
mL = zeros(size(ellL)); kL = zeros(size(ellL)); chk = zeros(size(ellL));
for i = 1:numel(ellL)
    [mL(i), w] = max_mean_es(R, Lam(ellL(i)), ellL(i) + 1e-9);
    kL(i) = nstocks(w);
    chk(i) = es_lambda_emp(L * w, Lam);
end

% ES frontiers at fixed levels
alphas = [0.90 0.95 0.99];
ellE = cell(1, 3); mE = cell(1, 3); kE = cell(1, 3);
for j = 1:3
    p0 = es_min(R, alphas(j));
    ellE{j} = linspace(p0, min(max(es_emp(L(:, best), alphas(j)), p0), 0.07), 60);
    mE{j} = zeros(size(ellE{j})); kE{j} = zeros(size(ellE{j}));
    for i = 1:numel(ellE{j})
        [mE{j}(i), w] = max_mean_es(R, alphas(j), ellE{j}(i) + 1e-9);
        kE{j}(i) = nstocks(w);
    end
end
save(fullfile('results', 'frontier_w0.mat'), 'vstar', 'ellL', 'mL', 'kL', 'alphas', 'ellE', 'mE', 'kE');

[~, w0] = max_mean_es(R, Lam(vstar), vstar + 1e-9);
lines = {sprintf('v* = %.2f%%, Lambda(v*) = %.3f, stocks at v*: %d', 100 * vstar, Lam(vstar), nstocks(w0)), ...
         sprintf('max |ES_Lambda(optimal portfolio) - ell| over the grid: %.1e', max(abs(chk(2:end) - ellL(2:end))))};
for a = [0.95 0.90]
    lt = Laminv(a);
    j = find(alphas == a);
    lines{end + 1} = sprintf('Lambda(ell) = %.2f at ell = %.2f%%: mean Lambda-ES %.4f%%, mean ES %.4f%%', ...
        a, 100 * lt, 100 * interp1(ellL, mL, lt), 100 * interp1(ellE{j}, mE{j}, lt)); %#ok<SAGROW>
end
write_lines(fullfile('results', 'frontier_summary.txt'), lines);

% Figure
XMAX = 5;
grays = {[0.30 0.30 0.30], [0.48 0.48 0.48], [0.65 0.65 0.65]};
styles = {'--', '-.', ':'};
blue = [0.145 0.490 0.878];
fig = figure('Units', 'centimeters', 'Position', [2 2 18.3 6.3], 'Color', 'w');
set(fig, 'DefaultTextInterpreter', 'latex', 'DefaultLegendInterpreter', 'latex', ...
    'DefaultAxesTickLabelInterpreter', 'latex');   % same LaTeX font for all labels
ax1 = subplot(1, 2, 1); hold on
ax2 = subplot(1, 2, 2); hold on
labels = {};
for j = 1:3
    s = 100 * ellE{j} <= XMAX;
    plot(ax1, 100 * ellE{j}(s), 100 * mE{j}(s), styles{j}, 'Color', grays{j}, 'LineWidth', 1.3);
    stairs(ax2, 100 * ellE{j}(s), kE{j}(s), styles{j}, 'Color', grays{j}, 'LineWidth', 1.3);
    labels{end + 1} = sprintf('$\\mathrm{ES}_{%g}$', alphas(j)); %#ok<SAGROW>
end
s = 100 * ellL <= XMAX;
plot(ax1, 100 * ellL(s), 100 * mL(s), '-', 'Color', blue, 'LineWidth', 2);
stairs(ax2, 100 * ellL(s), kL(s), '-', 'Color', blue, 'LineWidth', 2);
for a = [0.95 0.90]
    lt = 100 * Laminv(a); mt = 100 * interp1(ellL, mL, lt / 100);
    plot(ax1, lt, mt, 'ko', 'MarkerFaceColor', 'w', 'MarkerSize', 5, 'HandleVisibility', 'off');
end
legend(ax1, [labels, {'$\Lambda$-ES'}], 'Location', 'northwest', 'Box', 'off');
for ax = [ax1 ax2]
    xlim(ax, [2 XMAX]); box(ax, 'off');
    xlabel(ax, 'risk budget $\ell$ (weekly loss, \%)');
end
ylabel(ax1, 'optimal expected return (weekly, \%)');
ylabel(ax2, 'number of stocks');
title(ax1, '(a) Efficient frontiers', 'FontWeight', 'normal');
title(ax2, '(b) Number of stocks', 'FontWeight', 'normal');
save_pdf(fig, fullfile('results', 'frontier_lambda_es_w0.pdf'));
