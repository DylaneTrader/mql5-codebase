# MSB Pro ALGO Position Risk Monitor for MT5

- **Catégorie** : Indicators
- **Auteur** : [Kemal Mustafa Ozkan](https://www.mql5.com/en/users/mustafa_ozkan)
- **Publié** : 2026-09-12T20:51Z
- **Mis à jour** : 2026-11-15T18:53Z
- **Source** : https://www.mql5.com/en/code/77286
- **Fichiers** : `MSB_Pro_ALGO_Position_Risk_Monitor_V1_20.mq5`

> Free MT5 position risk monitor displaying stop-loss risk, account risk percentage, positions without SL and individual position risk directly on the chart.

## Description

MSB Pro ALGO Position Risk Monitor is a free visual risk monitoring indicator for MetaTrader 5.

The indicator analyzes currently open positions and displays their stop-loss risk directly on the chart.

[![MSB Pro ALGO Position Risk Monitor for MT5](https://c.mql5.com/18/198/Risk_monitor__1.png "MSB Pro ALGO Position Risk Monitor for MT5")](https://c.mql5.com/18/198/Risk_monitor.png "https://c.mql5.com/18/198/Risk_monitor.png")

[![MSB Pro ALGO Position Risk Monitor for MT5](https://c.mql5.com/18/198/risk__3.png "MSB Pro ALGO Position Risk Monitor for MT5")](https://c.mql5.com/18/198/risk__2.png "https://c.mql5.com/18/198/risk__2.png")

Main Features

• Total known open risk

• Account risk percentage

• Number of positions with Stop Loss

• Number of positions without Stop Loss

• Total open positions

• Total lot size

• Protected / breakeven Stop Loss count

• Maximum single-position risk

• Individual position risk table

• Symbol

• BUY / SELL position type

• Lot size

• Stop Loss price

• Monetary risk

• Risk percentage

• LOW RISK / MODERATE RISK / HIGH RISK status

• Warning when a position has no Stop Loss

• Automatic refresh

• Customizable risk thresholds and colors

Risk calculations use the broker's symbol specifications and MetaTrader 5 profit calculation functions.

Risk percentage is calculated relative to current account equity. If equity is unavailable, account balance is used as a fallback.

A Stop Loss at or beyond the entry price is considered protected and its remaining entry-to-stop loss risk is shown as zero.

If an open position has no Stop Loss, the dashboard warns that the total downside is unbounded while still displaying the known risk of positions that do have a Stop Loss.

The indicator is read-only.

It does not open, close or modify trades.

It contains no automatic trading strategy.

The indicator can work together with MSB Pro ALGO Neon Account Dashboard. When Auto Coexist is enabled, the risk monitor automatically tries to position itself beside the account dashboard on the same chart.

No DLLs, WebRequest, external APIs or additional files are required.

Installation

1. Download the indicator.

2. Open MetaTrader 5.

3. Attach MSB Pro ALGO Position Risk Monitor to any chart.

4. The monitor will automatically analyze current open positions.

5. Adjust panel position, refresh interval and risk thresholds from the Inputs tab if required.

| Input | Default | Description |
| --- | --- | --- |
| InpPanelX | 18 | Horizontal position of the panel on the chart |
| InpPanelY | 38 | Vertical position of the panel on the chart |
| InpRefreshSeconds | 1 | Dashboard refresh interval in seconds |
| InpMaxRows | 6 | Maximum number of open positions displayed |
| InpAutoCoexist | true | Automatically positions the Risk Monitor beside the Neon Account Dashboard |
| InpLowRiskPct | 2.00 | Upper threshold for LOW RISK |
| InpHighRiskPct | 5.00 | Threshold for HIGH RISK |
| InpAccentColor | — | Main neon accent color |
| InpAccentSoft | — | Secondary accent color |
| InpProfitColor | — | Color for protected/positive information |
| InpWarningColor | — | Color for warnings and moderate risk |
| InpLossColor | — | Color for high-risk alerts |

**Version 1.10 Update**

Added minimize/restore button to save chart space.  

* Added adjustable UI scale from 60% to 140%.
* Added optional memory for minimized state.
* Improved usability on different screen sizes.
* Risk calculation logic remains unchanged.

[![Version 1.10 Update](https://c.mql5.com/18/558/Risk_min__1.png "Version 1.10 Update")](https://c.mql5.com/18/558/Risk_min.png "https://c.mql5.com/18/558/Risk_min.png")

**What’s new in v1.20**

* Compact summary: all 8 metrics now fit in two thin lines, leaving much more room for positions.
* More positions: the default is now 12 rows and the maximum is 30 (previously limited to 8).
* Automatic panel height: the panel resizes to the number of open positions and never runs off the chart.
* Risk-based sorting: positions without a stop loss come first, followed by the highest risk. Totals always include every position, even if some rows do not fit.
* Fixed: rows no longer overflow the table, and the “+N more” line no longer overlaps the last row.
* Fixed: the minimized state now persists across timeframes.
* New inputs: InpCompactSummary (true) and InpSortByRisk (true).

[![](https://c.mql5.com/18/561/1__1.png)](https://c.mql5.com/18/561/1.png "https://c.mql5.com/18/561/1.png")

Developed by Kemal Mustafa Ozkan

MSB Pro ALGO
