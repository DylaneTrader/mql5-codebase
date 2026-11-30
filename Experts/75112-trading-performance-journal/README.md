# Trading Performance journal

- **Catégorie** : Experts
- **Auteur** : [Israr Hussain Shah](https://www.mql5.com/en/users/searchmixed)
- **Publié** : 2026-07-18T07:43Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/75112
- **Fichiers** : `TradingJournal.mq5`

> An institutional-grade trading journal and behavioral analytics suite designed to run entirely inside MetaTrader 5. The application is built as a single-file, zero-dependency dashboard that replaces standard terminal objects with a high-performance, double-buffered vector graphics pipeline (CCanvas). It provides real-time quantitative analysis, behavioral risk auditing, a vertical scrollable monthly calendar, and interactive log cards with inline note editing directly on the chart.

## Description

Key Features:

* Flicker-Free Vector GUI: Renders the entire dashboard onto a single-frame bitmap canvas, supporting auto-resize and high-DPI scaling with no terminal lag.
* Vertical Scrollable Calendar: A stacked monthly calendar grid (color-coded cyan for wins and red for losses) that scrolls dynamically using the mouse wheel.
* Interactive Log Cards: A vertical scrollable trades log displaying individual executions, grades, and an interactive pencil icon to input/edit custom notes directly on the chart.
* Behavioral Bias Diagnostics: Programmatically monitors and flags revenge trading, FOMO entries, panic liquidations, and discipline failures (such as widening stop-losses mid-trade).
* Institutional Quantitative Core: Calculates Sharpe, Sortino, Calmar, Ulcer Index, and System Quality Number (SQN), split into separate Long and Short trade profiles.
* 1,000-Path Monte Carlo Simulation: Employs bootstrap resampling of actual trade history to project capital drawdown paths and calculate mathematical Risk of Ruin.
* Cooperative Task Scheduler: Runs heavy statistical calculations and history scans in time-sliced chunks to prevent terminal thread freezing.
* Local Binary Storage: Automatically saves and restores customized notes, setups, and tags using a lightweight local binary format.

![dashboard](https://c.mql5.com/18/181/EURUSDH1_j1n.png "dashboard")
