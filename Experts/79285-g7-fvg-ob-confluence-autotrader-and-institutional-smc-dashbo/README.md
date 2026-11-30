# G7 FVG OB Confluence AutoTrader and Institutional SMC Dashboard

- **Catégorie** : Experts
- **Auteur** : [Sophea Khin](https://www.mql5.com/en/users/khinsophea)
- **Publié** : 2026-11-08T02:57Z
- **Mis à jour** : 2026-11-20T07:29Z
- **Source** : https://www.mql5.com/en/code/79285
- **Fichiers** : `G7_FVG_OB_Confluence_AutoTrader.mq5`

> Smart Money Concepts (SMC) Expert Advisor and on-chart analysis utility for MetaTrader 5 that detects overlapping M15 Order Blocks and Fair Value Gaps with real-time confluence scoring and daily drawdown protection.

## Description

**![G7 FVG OB Confluence AutoTrader and Institutional SMC Dashboard](https://c.mql5.com/18/561/G7_FVG_OB_Confluence_Screenshot_750x500__1.png "G7 FVG OB Confluence AutoTrader and Institutional SMC Dashboard")**

[**![G7 FVG OB Confluence AutoTrader](https://c.mql5.com/18/561/Screenshot_2026-11-08_081621__1.png "G7 FVG OB Confluence AutoTrader")**](https://c.mql5.com/18/561/Screenshot_2026-11-08_081621.png "https://c.mql5.com/18/561/Screenshot_2026-11-08_081621.png")

G7 FVG OB Confluence AutoTrader is an algorithmic trading system and quantitative trading utility developed for MetaTrader 5.

Unlike conventional indicators that trade individual Fair Value Gaps or isolated Order Blocks, the G7 system requires strict physical confluence: a trade entry is validated when an Order Block (OB) and an imbalance Fair Value Gap (FVG) coincide at the same price structure.

Featuring a dark-mode HUD directly on your chart, the system displays liquidity zones, macro news forecasts, USD correlation alignment, and multi-factor confluence scoring.

**Key Architectural Highlights**

1. Dual-Engine SMC Detection and Overlap Confluence Scans M15 Order Blocks identified by strong impulse displacement (> 1.6x ATR). Scans 3-bar Fair Value Gaps (FVG) where price imbalances have not yet been mitigated. Matches overlapping zones: When both an OB and an FVG align, the system draws a highlighted Confluence Zone on the chart.
2. 6-Card AI Confidence Radar The on-chart HUD computes a real-time confluence score (0% to 100%): Card 1: NY Zone Macro News - Detects upcoming high-impact USD events and enforces a news volatility filter. Card 2: USD Correlation (DXY) - Cross-analyzes US Dollar index alignment against the traded asset. Card 3: FVG / Imbalance - Displays active bullish/bearish imbalances and timeframes scanned. Card 4: SMC Liquidity Sweep - Evaluates Buy-Side (BSL) and Sell-Side (SSL) liquidity pool grabs. Card 5: ICT Order Block - Monitors supply and demand order blocks. Card 6: Overall AI Confidence - Computes weighted multi-factor confidence and cap-locks the score during conflicting market structure.
3. Interactive 1-Click Trader HUD Execute and manage trades directly from the chart: Interactive Lot Sizer: Increase or decrease lot size directly on the chart (+ / -). Dynamic SL and TP Controls: Adjust protective Stop Loss and Take Profit in pips without opening EA properties. Auto-Execute Toggle: Enable or disable autonomous entry on confluence detection with one click. 1-Click Action Buttons: Instant BUY, SELL, BREAKEVEN ALL, and CLOSE ALL controls.
4. Prop Firm Equity Protector Daily Loss Circuit Breaker: Automatically closes open positions and locks trading if daily equity drops past your threshold (default: -4.0%). Daily Profit Target Lock: Secures profits once the daily goal (default: +8.0%) is reached. Dynamic Breakeven Shield and Trailing Stop: Moves SL to entry (+ lock pips) once a trade moves into profit, with trailing stop options. Maximum Spread Filter: Rejects execution during rollover or high-spread news spikes.

**Input Parameters Guide**

SMC Analysis Settings

* InpSmcTimeframe:Timeframe for SMC zone scanning (Default: PERIOD\_M15).
* InpLookbackBars: Depth of bar history analyzed (Default: 150 bars).
* InpMinFvgPips: Minimum size in pips required to validate an FVG imbalance (Default: 3.0 pips).
* InpObDisplacementMult: ATR displacement impulse required for Order Blocks (Default: 1.6).
* InpRemoveMitigated: Automatically cleans mitigated zones from chart (Default: true).

**Confluence and Execution Settings**

* InpRequireOverlap:Requires physical overlap between OB and FVG (Default: true).
* InpOverlapTolerancePips: Proximity tolerance for zone matching (Default: 2.0 pips).
* InpTriggerMode: Execution trigger mode (Zone Touch / Mitigation / Bar Close).
* InpMinConfidenceToTrade: Minimum confluence percentage required to execute (Default: 70%).
* InpDefaultAutoTrade: Enable automatic execution on valid signal (Default: true).

**Risk and Trading Preferences**

* InpDefaultLot: Initial base lot size (Default: 0.01).
* InpDefaultSL\_Pips: Protective Stop Loss in pips (Default: 25.0 pips).
* InpDefaultTP\_Pips: Target Take Profit in pips (Default: 50.0 pips).
* InpEnableAutoBE: Automatically shifts SL to breakeven once in profit (Default: true).
* InpBETriggerPips: Profit distance in pips to trigger breakeven (Default: 15.0 pips).
* InpBELockPips: Guaranteed profit locked above entry price (Default: 3.0 pips).
* InpEnableTrailing: Activates dynamic trailing stop (Default: true).

**Prop Firm Shield and UI InpEnablePropGuard:**

* Enables daily drawdown circuit breaker (Default: true).
* InpMaxDailyLossPct: Maximum daily loss percentage before shutdown (Default: 4.0%).
* InpMaxDailyProfitPct: Maximum daily profit goal lock (Default: 8.0%).
* InpMaxSpreadAllowed: Maximum allowed spread in pips (Default: 4.0 pips).
* InpApplyChartTheme: Automatically applies Gold Bull / Red Bear chart styling (Default: true).
* InpShowWatermark: Renders subtle background watermark (Default: true).

**Recommended Setup and Best Practices Recommended Asset:**

* XAUUSD (Gold Spot),
* EURUSD,
* GBPUSD,
* US30,
* NAS100

**Recommended Timeframe:** M15 or M5 chart.

**Account Types:**Compatible with both Hedging and Netting accounts, Prop Firm challenge phases, and standard broker accounts.

**Requirements:**Enable "Allow Algo Trading" in your MetaTrader 5 terminal.
