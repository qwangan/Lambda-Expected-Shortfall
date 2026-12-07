%% Runs all computations of Sections 3.3 and 5 (about three minutes).
% Open MATLAB in this folder and type  run_all
% Before running, download data/SP500TR_daily.csv as explained in data/README.md.
addpath('code');
if ~exist('results', 'dir'), mkdir('results'); end
fig2_index        % Section 3.3, Figure 2
frontier          % Section 5.1, Figure 3
nb_vs_bisection   % Section 5.2, Figure 4
