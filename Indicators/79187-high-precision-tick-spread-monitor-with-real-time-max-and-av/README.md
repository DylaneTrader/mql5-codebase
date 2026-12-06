# High precision tick spread monitor with real time Max and Avg curves for MT4 and MT5.

- **Catégorie** : Indicators
- **Auteur** : [chen guang](https://www.mql5.com/en/users/pckr)
- **Publié** : 2026-11-05T01:06Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79187
- **Fichiers** : `SpreadMonitor.mq5`

> Real-time tick spread monitor that plots Maximum and Average spread curves per bar with points/pips display and local CSV persistence.

## Description

![spread monitor live vs demo](https://c.mql5.com/18/560/spread_monitor_live_vs_demo_750x394.png "spread monitor live vs demo")

Spread is one of the most critical execution friction points in modern retail trading, particularly for scalpers, algorithmic systems, and news traders. While standard MetaTrader terminal charts only reflect the single-point snapshot spread at the current millisecond, true market conditions fluctuate significantly across each candle. Substantial spread widenings during daily server rollovers (swap time), session transitions, and high-impact economic news releases are completely invisible on standard price charts.

The **Spread Monitor** indicator is an analytical subwindow diagnostic tool designed for both MetaTrader 4 and MetaTrader 5. It continuously tracks incoming live ticks and draws two distinctive statistical curves per bar: the **Maximum Spread** reached within that period, and the **Average Spread** across all captured ticks. This empirical data helps traders verify true broker execution quality and properly calibrate risk parameters.

### Underlying Concepts and Interpretation

* **Max Spread Curve (Tomato Line)**: Pinpoints the peak spread spike within each candlestick. This metric is essential for algorithmic traders to set realistic *Max Spread Allowed* protection filters on automated EAs, preventing orders from triggering during liquidity gaps.
* **Avg Spread Curve (Dodger Blue Line)**: Represents the true volume-weighted mean spread over the duration of the bar. It gives manual scalpers and day traders an objective benchmark of their actual transaction cost.
* **Live Subwindow Dashboard**: Displays current live spread, active bar average, active bar maximum, and recorded tick count in real time in the top-left corner of the indicator window.

### Recommended Symbols and Timeframes

This indicator is universal and can be attached to any financial instrument, including Forex currency pairs (EURUSD, GBPUSD, USDJPY), Gold (XAUUSD), equity indices, and crypto CFDs. It is most informative on lower timeframes such as **M1, M5, and M15**, where intra-bar spread widening is most prominent during session rollovers and macroeconomic releases.

### Description of Input Parameters

All external parameters are documented below to allow convenient configuration directly from the Inputs dialog:

| Parameter | Default Value | Description |
| --- | --- | --- |
| **InpUsePips** | false | Display measurement unit. Set to **true** to display in standard 4-digit Pips (e.g., 1.5 pips), or **false** for raw 5-digit Points (e.g., 15 points). |
| **InpTickHistoryBars** *(MT5 only)* | 500 | Number of historical bars to automatically reconstruct using MT5 native tick history (CopyTicksRange). Set to 0 to disable historical backfill. |
| **InpSaveToFile** | true | Enables automatic local CSV history caching. Preserves accumulated tick spread statistics across terminal restarts and chart timeframe changes. |
| **InpShowDashboard** | true | Toggles the real-time subwindow text dashboard showing Current, Avg, Max spreads and Tick count. |
| **InpTextColor** | clrSilver | Color of the dashboard text overlay in the subwindow. |
| **InpFontSize** | 9 | Font size used for the subwindow real-time dashboard. |

  

*Note: On MetaTrader 4, legacy history files do not record historical tick spreads, so the indicator records live ticks while connected. On MetaTrader 5, the indicator leverages native local tick storage to accurately reconstruct past bar spreads immediately upon loading.*
