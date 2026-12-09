# MATRIX SESSION ANALYZER LITE

- **Catégorie** : Experts
- **Auteur** : [Asaad Mahdi Hadi Almayyahi](https://www.mql5.com/en/users/asaadmahdi33)
- **Publié** : 2026-12-09T11:30Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80776
- **Fichiers** : `MATRIX_SESSION_ANALYZER_LITE_V3_21.mq5`

> Free MT5 trading analytics tool for individual EA performance, Magic Number discovery, session heatmaps, historical What-If analysis, drawdown evaluation, Monte Carlo simulation and CSV reporting. Read-only operation without trade execution.

## Description

MATRIX SESSION ANALYZER LITE — V3.21

**Professional Trading Performance & Risk Analytics for MetaTrader 5**

Developed by MATRIX LAB, MATRIX SESSION ANALYZER LITE is a free, read-only analytical tool designed for Expert Advisor developers, algorithmic traders and manual traders.

The program analyzes completed trading positions using the account's available trading history. It helps users identify performance patterns, compare trading bots, investigate historical risk and evaluate trading hours.

## Main Features

* Automatic discovery of historical EA activity through Magic Numbers.
* Independent performance analysis for each EA.
* Interactive hourly and weekly profit/loss heatmap.
* Automatic weekend detection.
* Trading session analysis.
* Historical What-If analysis by excluding selected entry hours.
* Realized drawdown and recovery factor analysis.
* Monthly performance comparison.
* Chronological discovery and validation analysis.
* Walk-forward research.
* Monte Carlo bootstrap simulation with equal-length comparisons.
* Live account monitoring.
* Internal data consistency diagnostics.
* CSV report export.
* Light and dark themes.
* Draggable and collapsible interface.

## Bot Center

The Bot Center identifies Magic Numbers from available account records and displays individual performance statistics, including net profit, completed positions, win rate, profit factor and realized drawdown.

Select a Magic Number to analyze the corresponding trading history independently. Unique Magic Numbers are required for reliable EA attribution. Magic Number 0 may include manual trades or EAs without a unique identifier.

## Session Heatmap

The heatmap groups completed positions by their original entry day and hour using broker server time.

Green cells represent positive net results, red cells represent negative net results, and neutral cells indicate zero results or unavailable activity.

Users can select individual hours to evaluate how excluding those historical positions would affect realized performance.

## Risk Analytics

The risk module compares original and filtered historical performance, including cumulative closed profit/loss, maximum realized drawdown, consecutive losing close-time groups and recovery factor.

These calculations are based on realized results rather than floating equity.

## Monte Carlo Simulation

The simulation uses historical close-time groups sampled with replacement. By default, both scenarios use an equal number of draws per simulation.

The results include median drawdown, the 95th percentile of drawdown, the 5th percentile of net profit and median net profit.

The simulation is intended for historical risk exploration and does not predict future returns.

## Input Parameters

| Parameter | Default | Description |
| --- | --- | --- |
| LookbackDays | 90 | Historical entry-date analysis period |
| SymbolFilter | Empty | Empty includes all symbols |
| MagicFilter | -1 | Includes all Magic Numbers |
| DarkTheme | true | Enables the dark interface |
| RefreshSeconds | 120 | History refresh interval in seconds |
| ExportCSVOnStart | false | Exports CSV reports at startup |
| MinHourSamples | 5 | Minimum completed positions for hourly ranking |
| ValidationMinSamples | 10 | Minimum hourly samples per validation split |
| AsiaStart | 0 | Asian session start hour |
| LondonStart | 8 | London session start hour |
| NewYorkStart | 13 | New York session start hour |
| WalkForwardFolds | 3 | Number of chronological validation folds |
| RiskMinPositions | 20 | Minimum sample requirement for risk research |
| MonteCarloRuns | 500 | Number of bootstrap simulations |
| MonteCarloSeed | 2026 | Random seed for reproducible simulations |
| RealizedDrawdownAlert | 0 | Drawdown alert threshold; zero disables it |
| LiveRefreshSeconds | 2 | Bot Center refresh interval |
| UIFontScale | 1.0 | Interface text scaling |
| LiveFrameMs | 250 | Live interface refresh interval in milliseconds |
| DraggablePanel | true | Enables panel movement |
| AutoWeekend | true | Automatically hides unused weekend rows |
| ReducedMotion | false | Disables live value highlight effects |
| BotAliases | Empty | Custom names for Magic Numbers |
| EqualMonteCarloHorizon | true | Uses equal simulation lengths |

Session hours use broker server time and do not automatically adjust for daylight saving time.

## Installation

1. Open MetaTrader 5.
2. Place the MQ5 file inside the MQL5/Experts directory.
3. Compile the file using MetaEditor.
4. Open a separate chart and attach the Expert Advisor.
5. Allow the analyzer to read available account history.

The tool is not dependent on the chart timeframe. Any symbol and timeframe may be used for its dashboard. Hedging accounts are recommended and were used during functional testing.

## Important Limitations

* The program does not open, modify or close trades.
* It does not inspect EA source code.
* Historical Magic Numbers do not establish whether an EA is currently running.
* Reliable analysis depends on available account history and sufficient samples.
* Mixed-Magic and unsupported position lifecycles may be excluded.
* Historical What-If analysis is not a strategy backtest.
* Internal diagnostics do not guarantee complete broker history.
* Historical performance and simulations do not guarantee future profitability.

**MATRIX LAB — Free Edition**

![Overview & Smart Heatmap](https://c.mql5.com/18/564/MATRIX_Overview_V320_CodeBase1.png "Overview & Smart Heatmap")![Risk Analytics](https://c.mql5.com/18/564/MATRIX_Risk_V320_CodeBase2.png "Risk Analytics")![Monte Carlo](https://c.mql5.com/18/564/MATRIX_Monte_Carlo_V321_CodeBase3.png "Monte Carlo")![Diagnostics](https://c.mql5.com/18/564/MATRIX_Diagnostics_V321_CodeBase4.png "Diagnostics")
