# Hon APS Advanced Pattern Scanner with DOM and  News Integration

- **Catégorie** : Experts
- **Auteur** : [Christopher Adie](https://www.mql5.com/en/users/adiec7)
- **Publié** : 2026-04-06T17:21Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/71521
- **Fichiers** : `Hon-APS.mq5`, `Hon-APS-Dashboard.mqh`, `Hon-NewsTrader.mqh`

> Hon-APS (Advanced Pattern Scanner) is a sophisticated, open-source Expert Advisor for MT5. Unlike typical retail bots relying on lagging indicators, Hon-APS trades structural breakouts backed by quantitative Order Flow algorithms. It actively scans for classical chart patterns (e.g., Head & Shoulders, Bottoms, Triangles) and validates entries using L2 Order Book absorption and bid/ask imbalances. Complete with a polished on-chart UI, true Kelly Criterion risk management, and a robust macroeconomic news scraper, it's designed for prop-firm viability and high-end capital preservation.

## Description

### Brief Description

An institutional-grade Expert Advisor that trades classical chart patterns (Cup & Handle, Flags, Bottoms) validated by real-time Order Book (DOM) volume absorption and protected by a multi-source macroeconomic news filter.

[![HON APS dashboard ](https://c.mql5.com/18/178/WhatsApp_Image_2026-04-05_at_10_05_21_AM__1.jpeg "HON APS dashboard ")](https://c.mql5.com/18/178/WhatsApp_Image_2026-04-05_at_10_05_21_AM.jpeg "https://c.mql5.com/18/178/WhatsApp_Image_2026-04-05_at_10_05_21_AM.jpeg")

### What ideas is the code based on?

Most algorithmic trading systems rely on lagging indicators. Hon-APS is based on the idea that **structural price action combined with quantitative volume flow provides the highest probability entries.**

The system operates on three core pillars:

1. **Dynamic Pattern Recognition:** The EA actively scans the chart for structural formations (Head & Shoulders, Double/Rounding Bottoms, Triangles, Flags).
2. **Order Flow & DOM Validation:** Once a pattern breakout occurs, the EA reads the Level 2 Order Book ( MarketBookGet ) to calculate bid/ask imbalances and true volume absorption. If the broker does not support DOM, it uses tick volume estimation as a smart fallback.
3. **Advanced Risk Control:** Trades are sized using a modified Kelly Criterion. The system dynamically monitors correlated exposure and enforces hard daily and weekly drawdown limits to protect capital.

### How can the indications be interpreted?

The EA operates fully autonomously, but its logic is transparently displayed via a professional on-chart dashboard.

* **KAMA Trend:** Indicates the current overarching market direction (Bullish/Bearish/Neutral) to filter trades against the trend.
* **Volume Imbalance/Absorption:** Breaks out are only taken if aggressive limit orders at support/resistance are absorbed by the dominant trend.
* **News Filter Status:** Shows when trading is temporarily halted due to an incoming high-impact macroeconomic event.

### Suitable Symbols and Timeframes

* **Recommended Symbols:** Major Forex Pairs (EURUSD, GBPUSD) and Indices (US30, NAS100). The EA includes adaptive spread control for Crypto and Indices.
* **Recommended Timeframe:** H1 (1-Hour) or H4 (4-Hour) charts are best suited for structural pattern formations.

### Description of  #include  Files Used

The EA utilizes two custom include files to compartmentalize complex logic:

1. **Hon-APS-Dashboard.mqh** : Responsible for rendering a modern, interactive GUI on the chart. It calculates and draws real-time account metrics, active risk, market trends, and DOM visualizations without cluttering the main trading logic.
2. **Hon-NewsTrader.mqh** : A robust macroeconomic event handler. It actively checks the internal MQL5 Economic Calendar AND scrapes external web sources (Forex Factory JSON / Forexprostools HTML) to automatically pause the EA before high-impact news releases.

### Description of Main External Variables (Inputs)

* **BaseRiskPercent  /  UseKellyCriterion** : Determines the position sizing model for each trade.
* **MaxDailyLoss  /  MaxWeeklyLoss** : Hard equity stops to prevent catastrophic drawdowns (ideal for prop firm trading).
* **Pattern Toggles ( TradeCupHandle ,  TradeFlags , etc.)**: Allows the user to toggle which specific chart structures they want the EA to scan for.
* **RequireVolumeConfirmation** : When set to true, the EA will only enter a pattern breakout if it is accompanied by an institutional volume multiplier.
* **Adaptive Moving Average ( UseKAMAFilter )**: KAMA periods and slope thresholds used to ensure trades are only placed in the direction of the macro trend.
* **UsePartialProfits  & Trailing Stops ( InitialTrailingATR )**: Engages an ATR-based progressive trailing stop and takes partial profits at structured Risk-to-Reward levels (1R, 2R).
