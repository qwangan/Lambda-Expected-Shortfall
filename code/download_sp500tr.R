# Downloads the daily closing values of the S&P 500 Total Return index
# (Yahoo Finance ticker ^SP500TR) and writes data/SP500TR_daily.csv,
# restricted to the period used in the paper (4 January 1988 - 27 November 2026).
# Run from the package root:  Rscript scripts/download_sp500tr.R
# Requires the R package quantmod (install.packages("quantmod")).
library(quantmod)
x <- getSymbols("^SP500TR", src = "yahoo", from = "1988-01-01", to = "2026-11-28",
                auto.assign = FALSE)
df <- data.frame(Date = index(x),
                 Close = as.numeric(Cl(x)),
                 AdjClose = as.numeric(Ad(x)))
df <- df[df$Date >= as.Date("1988-01-04") & df$Date <= as.Date("2026-11-27"), ]
write.csv(df, "data/SP500TR_daily.csv", row.names = FALSE)
cat("SP500TR:", format(min(df$Date)), "-", format(max(df$Date)), nrow(df), "rows\n")
