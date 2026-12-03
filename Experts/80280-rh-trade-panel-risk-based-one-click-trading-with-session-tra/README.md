# RH Trade Panel - Risk-Based One-Click Trading with Session Tracker

- **Catégorie** : Experts
- **Auteur** : [Rokugen Hidaka](https://www.mql5.com/en/users/mugenhidaka)
- **Publié** : 2026-12-02T10:47Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80280
- **Fichiers** : `RH_TradePanel.mq5`

> Manual one-click trading panel for MetaTrader 5. Calculates the lot size from your risk % and stop loss (always rounded down), places SL/TP by pips and reward:risk, and manages trades with breakeven, trailing stop and Close All (only its own trades). Shows balance, equity, spread, floating P/L and an Asia / London / New York session tracker. No trading strategy inside: trades open only when you click BUY or SELL.

## Description

RH Trade Panel is a manual trading assistant for MetaTrader 5. You decide the direction; the panel handles position size, stop loss, take profit and trade management. It contains no trading strategy and opens trades only when you click BUY or SELL.

![RH Trade Panel](https://c.mql5.com/18/562/panel__1.png "RH Trade Panel")

**How it works**

* **Risk-based lot size.** Lot = (balance x Risk %) / loss per lot at the stop loss. The result is always rounded DOWN to the volume step, so the money at risk never exceeds your setting. If the result is below the broker's minimum lot, the panel refuses to trade and tells you why.
* **SL / TP.** Set the stop loss in pips and a reward:risk ratio (0 = no take profit). The panel shows the real price distance of SL and TP and the size of 1 pip, so the setting is never ambiguous. The broker's minimum stop level is respected.
* **Pip size.** Auto: 10 points on 3/5-digit FX quotes, 0.1 for gold (XAU), 0.01 for silver (XAG). You can override it with an input.
* **Breakeven.** Moves the SL to the open price + offset, only for positions already in profit.
* **Trailing stop.** ON/OFF button. Starts after a set profit and follows price at a set distance. The SL only moves in your favour.
* **Close All.** Closes only the positions opened by this panel (same magic number) on the current symbol. Manual trades and other EAs are not touched.
* **Information.** Balance, equity, spread, number of positions, floating P/L, and an Asia / London / New York session tracker (GMT based, DST not applied).

**Inputs**

* InpRiskPercent - risk per trade, % of balance (max 5)
* InpSLPips - default stop loss in pips
* InpRR - default reward:risk (0 = no TP)
* InpPointsPerPip - points per pip, 0 = auto
* InpBEOffsetPips - breakeven offset in pips
* InpTrailStartPips / InpTrailDistPips - trailing start and distance in pips
* InpMagic - magic number used to identify the panel's trades
* InpSlippagePoints - maximum slippage in points
* InpAsiaStart/End, InpLondonStart/End, InpNYStart/End - session hours in GMT
* InpPanelX / InpPanelY - panel position

Risk %, SL pips and R:R can also be changed directly on the panel; press Enter to apply.

**Symbols and timeframe**

Works on any symbol and timeframe (tested on XAUUSD and EURUSD on a demo account). Algo trading must be enabled. Chart buttons do not work in the Strategy Tester, so please try the panel on a demo account first.

This tool does not predict the market and does not guarantee any result. Always test on a demo account before using real money.
