# Data

## SP500.xlsx (included)

Weekly linear returns, adjusted for dividends and stock splits, of the 442 constituents
of the S&P 500 index with at least ten years of observations, November 2004 to April 2016
(595 weeks). Sheet `Assets_Returns` (595 x 442) is used in Sections 5.1 and 5.2; sheet
`Index_Returns` is not used.

Source: Bruni, R., Cesarone, F., Scozzari, A. and Tardella, F. (2016). Real-world datasets
for portfolio selection and solutions of some stochastic dominance portfolio models.
*Data in Brief*, 8, 858-862, https://doi.org/10.1016/j.dib.2016.06.031 (supplementary
material). The dataset is published under the Creative Commons Attribution 4.0 license
(CC BY 4.0) and is redistributed here unchanged under the same license.

SHA-256: `1c5fc2a7ff2ca3a9adc111c27b7f92d615ffd52a0dcf7fc11b396b3cc740d5ad`

## SP500TR_daily.csv (not included, must be downloaded)

Daily closing values of the S&P 500 Total Return index (Yahoo Finance ticker `^SP500TR`),
4 January 1988 to 27 November 2026 (9800 trading days), used in Section 3.3. The terms of
use of Yahoo Finance do not allow redistribution, so the file is not included. To obtain
it, run from the package root

    Rscript code/download_sp500tr.R

which writes `data/SP500TR_daily.csv` with columns `Date, Close, AdjClose`.

The file used in the paper was retrieved in November 2026 and has SHA-256
`fd1f171cf87693f73c833efdf9f07811c1e6afbd8ac563cbd1d10803e50de427`. Yahoo Finance may
revise historical values, so a newly downloaded file may differ slightly. The time series
of the four risk measures computed from the original file are provided in
`results/fig2_series.csv`, so that Figure 2 and the numbers in Section 3.3 can be checked
without the raw data.
