# Religion in Europe, 2036: Spain

Individual homework for the Sociology course at Kyiv School of Economics (KSE).

## Data Source
* **Dataset:** World Values Survey (WVS) Time-Series 1981–2022 (`Trends_VS_1981_2022_Rds_v4_1.rds`, DOI: `10.14281/18241.27`), filtered for **Spain** (`S003 = 724`, 5 waves: 1990, 1995, 2000, 2007, 2011; $N = 6,319$).
* Raw data files (`.rds`, `.zip`) are excluded from this repository in accordance with WVSA redistribution terms.

## Repository Structure
* `analysis.R` — R script for data cleaning, cohort calculations, logistic regression forecasting (Cohort-only vs. APC models with 300 bootstrap replications), back-cast validation, and plotting.
* `fig1_cohorts.png`, `fig2_forecast.png` — cohort trajectories and 2036 scenario forecast range.
* `table_*.csv` — exported summary tables (`table_cohort_by_wave.csv`, `table_totals_by_wave.csv`, `table_forecast_2036.csv`, `table_backcast.csv`).
* `scenario.md` — one-page scenario of religion in Spain in 2036 for a general reader.
* `AI_log.md` — required log of AI usage and source verification.
* `MY_FORECAST.md` — personal forecast committed as the final step.
