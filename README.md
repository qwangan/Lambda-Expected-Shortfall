# Replication package for "Lambda Expected Shortfall"

Replication package for "Lambda Expected Shortfall" by F. Bellini, M. Huang, Q. Wang, and R. Wang

This package contains the MATLAB code and the data that reproduce the numerical results
of Sections 3.3 and 5 of the paper (Figures 2, 3 and 4 and the numbers quoted in the text).
Figure 1 is a schematic illustration drawn directly in LaTeX and requires no computation.

## Contents

    README.md                     this file
    LICENSE                       MIT license (code); the data license is in data/README.md
    run_all.m                     runs all computations
    data/
      README.md                   sources, licenses and checksums of the data
      SP500.xlsx                  weekly returns of 442 S&P 500 stocks (Bruni et al. 2016, CC BY 4.0)
    code/
      fig2_index.m                Section 3.3, Figure 2
      frontier.m                  Section 5.1, Figure 3
      nb_vs_bisection.m           Section 5.2, Figure 4
      es_min.m                    linear program for the minimal ES curve ψ(α) and its derivative
      psi_one.m                   linear program for ψ(1)
      max_mean_es.m               linear program for the mean–ES problem
      bisect_lambda_es.m          bisection for the minimal Λ-ES
      newton_bisect_lambda_es.m   safeguarded Newton–bisection for the minimal Λ-ES
      es_sorted.m, es_emp.m       empirical ES
      es_lambda_emp.m             empirical Lambda-ES
      save_pdf.m, write_lines.m   output utilities
      download_sp500tr.R          downloads data/SP500TR_daily.csv from Yahoo Finance (R)
    results/                      output of the code

## Software and hardware

- MATLAB R2020a or later with the Optimization Toolbox (`linprog`); no other toolbox or
  commercial solver is needed. The results in `results/` were obtained with MATLAB R2022a.
- R with the package `quantmod`, only to download the S&P 500 Total Return index.
- The code runs in a few minutes on a standard laptop.

## Replication

1. Download the S&P 500 Total Return index (see `data/README.md`): from the package
   root, `Rscript code/download_sp500tr.R`.
2. Open MATLAB in the package root and type `run_all`. This runs

| Script | Reproduces | Output |
|---|---|---|
| `code/fig2_index.m` | Section 3.3, Figure 2 | `results/index_daily.pdf`, `results/fig2_summary.txt`, `results/fig2_series.csv` |
| `code/frontier.m` | Section 5.1, Figure 3 | `results/frontier_lambda_es_w0.pdf`, `results/frontier_summary.txt`, `results/frontier_w0.mat` |
| `code/nb_vs_bisection.m` | Section 5.2, Figure 4 | `results/nb_vs_bisection_2.pdf`, `results/nb_summary.txt`, `results/nb_results.mat` |

The text files in `results/` contain the numbers quoted in the paper:

- **Section 3.3.** Across 8,550 rolling windows,
  $`\mathrm{ES}_{0.975}\le\mathrm{ES}_{\Lambda}\le\mathrm{ES}_{0.99}`$.
  The endogenous confidence level ranges from 0.976 to 0.990.
  The ratio $`\mathrm{ES}_{\Lambda}/\mathrm{VaR}_{\Lambda}`$ ranges from 1.13 to 1.47, with a median of 1.28.
- **Section 5.1.** The smallest feasible budget is $`v^\ast=3.02\%`$,
  with $`\Lambda(v^\ast)=0.967`$ and 19 stocks. The $`\Lambda`$-ES frontier crosses
  the $`\mathrm{ES}_{0.95}`$ and $`\mathrm{ES}_{0.90}`$ frontiers at
  $`\ell=3.38\%`$ and $`\ell=4\%`$, respectively.
- **Section 5.2.** Across 26 windows, bisection requires 11–15 linear programs per window
  (363 total), and Newton–bisection requires 4–6 (139 total).
  Both methods return the optimal value within $`10^{-6}`$.

The number of Newton–bisection steps can differ by one in a few windows with a different
linear programming solver or version: when the ES-minimizing portfolio is not unique, the
derivative of $`\psi`$ is computed at the minimizer returned by the solver (Proposition
EC.3(iii) of the paper). The optimal values do not depend on the solver.

## Citation

If you use this code or data, please cite the paper. The DOI of this package will be
assigned by the journal.
