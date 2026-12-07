# Risk Based Position Size Calculator

- **Catégorie** : Indicators
- **Auteur** : [Olamide Daniel Adebayo](https://www.mql5.com/en/users/stridz_z)
- **Publié** : 2026-08-09T16:59Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/75915
- **Fichiers** : `RiskBasedPositionSizeCalculator_y2h.mq5`

> Draggable Entry, Stop-Loss and Take-Profit lines with a live on-chart panel that calculates the exact lot size for a chosen account risk. No manual math, no guessing drag the lines, read the size.

## Description

### Risk-Based Position Size Calculator

### The idea behind it

Position sizing is arithmetic, not judgment — but it is arithmetic traders routinely skip or rush under pressure, and the tick-value formula changes from symbol to symbol (a point on Gold is not worth the same as a point on a FX pair or an index). This indicator removes both problems. It places three draggable horizontal lines — Entry, Stop Loss and an optional Take Profit — directly on the chart. As you drag them to match your actual setup, an on-chart panel recalculates the stop distance, the direction, the exact lot size for your chosen risk, and the reward-to-risk ratio, all live.

The lot size is derived from the symbol's own tick value and tick size via SymbolInfoDouble() , so the same indicator gives a correct answer on Gold, FX majors, indices or crypto CFDs without any manual recalibration, and the result is automatically rounded to the symbol's allowed volume step, minimum and maximum.

### How to interpret it

* **Entry line** — drag to your intended entry price. Its position relative to the Stop line determines whether the panel reads the setup as BUY or SELL.
* **Stop Loss line** — drag to your intended stop. The distance between this and the Entry line, converted through the symbol's tick value, is what the position size is solved for.
* **Take Profit line** (optional) — drag to your target. When shown, the panel also reports the reward in account currency and the resulting reward-to-risk ratio.
* **The info panel** — updates instantly while dragging (via OnChartEvent ) and on every new tick as a fallback, showing Direction, Entry, Stop (in price and points), Risk amount, calculated position Size, and — when Take Profit is enabled — TP, Reward and R:R.
* **Risk basis** — the risk amount behind the calculation can be set as a percentage of balance, a percentage of equity, or a fixed money amount, depending on how you manage risk.

### External variables (inputs)

| Input | Default | Purpose |
| --- | --- | --- |
| InpRiskMode | % of Balance | Chooses the risk basis: percent of account Balance, percent of account Equity, or a Fixed Money amount. |
| InpRiskPercent | 1.0 | Risk percentage used when the basis is Balance or Equity. |
| InpRiskMoney | 100.0 | Fixed risk amount (in account currency) used when the basis is Fixed Money. |
| InpDefaultStopPoints | 200 | Initial distance (in points) between the Entry and Stop lines the first time the indicator loads. |
| InpShowTakeProfitLine | true | Shows a third draggable line for the Take Profit and adds Reward/R:R to the panel. |
| InpDefaultRewardMultiple | 2.0 | Initial Take Profit distance, expressed as a multiple of the default stop distance, on first load. |
| InpEntryLineColor / InpStopLineColor / InpTPLineColor | DodgerBlue / Red / Lime | Independent colors for each of the three lines. |
| InpPanelCorner | Left Upper | Chart corner the info panel is anchored to. |
| InpPanelXDistance / InpPanelYDistance | 12 / 18 | Panel offset from the chosen corner, in pixels. |
| InpPanelFontSize | 9 | Font size used for the panel text. |
| InpPanelTextColor / InpPanelBgColor | White / Dark Gray | Panel text and background colors. |

### Recommended use

Works on any symbol and any timeframe — the position-size math is fully symbol-aware via SYMBOL\_TRADE\_TICK\_VALUE and SYMBOL\_TRADE\_TICK\_SIZE , so it does not need separate handling for FX, metals, indices or crypto. The lines are draggable chart objects only: this indicator calculates a position size, it does not place, modify or manage any order, so it is safe to run on any account type (hedging or netting) alongside any EA.

On symbols with very small tick values relative to account currency, extremely tight stops may produce a lot size above the symbol's maximum allowed volume; the panel always shows the size after it has been clamped to SYMBOL\_VOLUME\_MIN / SYMBOL\_VOLUME\_MAX , so compare the displayed size against your intended risk if the stop is unusually tight.

All chart objects are created under a single internal name prefix and are fully removed via ObjectsDeleteAll() in OnDeinit() when the indicator is detached, so it leaves nothing behind on the chart.

![](https://c.mql5.com/18/183/RiskCalc_screenshot_71t.png)  

*Fig. 1. Draggable Entry/Stop/Take-Profit lines with the live position-size panel on XAUUSD M15. Rendered in black and white per the Code Base image guidelines (750×500 px).*
