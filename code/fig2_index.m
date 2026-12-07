%% Section 3.3, Figure 2
% Lambda-VaR, Lambda-ES, ES_0.975 and ES_0.99 of the daily losses of the S&P 500
% Total Return index, in rolling windows of 1250 trading days.
%
% Input : data/SP500TR_daily.csv (see data/README.md for how to obtain it)
% Output: results/index_daily.pdf, results/fig2_summary.txt, results/fig2_series.csv
% Run from the package root (or via run_all.m).

T = readtable(fullfile('data', 'SP500TR_daily.csv'));
p = T.AdjClose;
loss = -(p(2:end) ./ p(1:end-1) - 1);      % daily losses = negative returns
dates = T.Date(2:end);
n = 1250;                                  % window length
N = numel(loss);

% Lambda of eq. (logistic_bounded): decreases from 0.99 to 0.975
c = 0.04; beta = 194.6;
Lam = @(x) 0.975 + 0.015 ./ (1 + exp(beta * (x - c)));
Laminv = @(q) c + log(0.015 ./ (q - 0.975) - 1) / beta;   % Lam(Laminv(q)) = q

nw = N - n + 1;
Rm = zeros(nw, 4);                         % columns: Lambda-VaR, Lambda-ES, ES_0.975, ES_0.99
for t = n:N
    s = sort(loss(t-n+1:t));
    cs = [flipud(cumsum(flipud(s))); 0];   % cs(j) = sum(s(j:n))
    ES = @(a) es_sorted(s, cs, a);
    % Lambda-VaR = inf{x : F_n(x) >= Lam(x)}
    lv = s(end);
    for i = 1:n
        q = i / n;
        if i < n, hi = s(i+1); else, hi = Inf; end
        if q >= 0.99
            lo = s(i);
        elseif q <= 0.975
            continue
        else
            lo = max(s(i), Laminv(q));
        end
        if lo < hi, lv = lo; break; end
    end
    % Lambda-ES by bisection: crossing of x -> ES_{Lam(x)} with the identity
    lo = ES(0.975); hi = ES(0.99);
    for it = 1:60
        m = 0.5 * (lo + hi);
        if ES(Lam(m)) > m, lo = m; else, hi = m; end
    end
    Rm(t-n+1, :) = [lv, 0.5 * (lo + hi), ES(0.975), ES(0.99)];
end
Rm = 100 * Rm;                             % in percent
d = dates(n:end);
lev = Lam(Rm(:, 2) / 100);
ratio = Rm(:, 2) ./ Rm(:, 1);

ok = all(Rm(:, 2) >= Rm(:, 3) - 1e-9) && all(Rm(:, 2) <= Rm(:, 4) + 1e-9);
lines = {sprintf('windows: %d (first ends %s, last ends %s)', nw, ...
                 datestr(d(1), 'yyyy-mm-dd'), datestr(d(end), 'yyyy-mm-dd')), ...
         sprintf('ES_0.975 <= Lambda-ES <= ES_0.99 in all windows: %d', ok), ...
         sprintf('endogenous level Lambda(ES_Lambda): min %.4f, max %.4f', min(lev), max(lev)), ...
         sprintf('ratio ES_Lambda/VaR_Lambda: min %.3f, median %.3f, max %.3f', ...
                 min(ratio), median(ratio), max(ratio))};
write_lines(fullfile('results', 'fig2_summary.txt'), lines);

fid = fopen(fullfile('results', 'fig2_series.csv'), 'w');
fprintf(fid, 'window_end,LambdaVaR,LambdaES,ES975,ES99\n');
ds = datestr(d, 'yyyy-mm-dd');
for i = 1:nw
    fprintf(fid, '%s,%.10f,%.10f,%.10f,%.10f\n', ds(i, :), Rm(i, :));
end
fclose(fid);

% Figure
fig = figure('Units', 'centimeters', 'Position', [2 2 19 7], 'Color', 'w');
hold on
plot(d, Rm(:, 4), '--', 'Color', [0.145 0.490 0.878], 'LineWidth', 1.1);
plot(d, Rm(:, 3), ':',  'Color', [0.949 0.651 0.000], 'LineWidth', 1.3);
plot(d, Rm(:, 2), '-',  'Color', [0.957 0.447 0.188], 'LineWidth', 1.2);
plot(d, Rm(:, 1), '-.', 'Color', [0.000 0.722 0.580], 'LineWidth', 1.1);
hold off
box off; grid on; set(gca, 'XGrid', 'off', 'FontName', 'Times', 'FontSize', 10);
ylim([0 7.8]); xlim([d(1) d(end)]);
ylabel('Daily loss (%)');
legend({'$\mathrm{ES}_{0.99}$', '$\mathrm{ES}_{0.975}$', '$\Lambda$-ES', '$\Lambda$-VaR'}, ...
       'Interpreter', 'latex', 'Location', 'northwest', 'Orientation', 'horizontal', 'Box', 'off');
save_pdf(fig, fullfile('results', 'index_daily.pdf'));
