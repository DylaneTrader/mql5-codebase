# Channel Breakout EA with ATR trailing stop and risk-percent sizing

- **Catégorie** : Experts
- **Auteur** : [Bolot Aliev](https://www.mql5.com/en/users/alikantar)
- **Publié** : 2026-12-01T16:46Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/78886
- **Fichiers** : `ChannelBreakoutEA.mq5`

> Donchian channel breakout Expert Advisor with EMA trend filter, ATR stop, ATR trailing stop, break-even and position size from risk % of balance.

## Description

![](https://c.mql5.com/18/560/ChannelBreakoutEA_balance__1.png)A simple, fully commented trend-following Expert Advisor for MetaTrader 5. It opens a trade when a bar closes beyond the highest high or the lowest low of the previous N bars (Donchian channel breakout). An optional EMA filter allows longs only above the EMA and shorts only below it.

Signals are calculated once per bar on the closed bar, so testing with "Open prices only" and "Every tick" gives the same entries. The EA keeps one position per symbol and magic number, so it can run on several charts at once.

**Risk and exits**

* The initial stop-loss is k x ATR and is sent together with the order.
* The lot size is calculated so that the loss at the stop equals the chosen percentage of the balance. The volume is rounded down to the volume step; if it is below the minimum lot, the trade is skipped.
* The stop moves to break-even after the price closes +R in profit (R = the initial stop distance).
* The ATR trailing stop follows the bar close and only moves in the trade's favour.

**Inputs**

* InpChannel (20) - channel length in bars
* InpUseEMA (true), InpEMA (200) - EMA trend filter on/off and its period
* InpATR (14) - ATR period
* InpStopATR (1.5) - initial stop in ATR
* InpTrailATR (3.0) - trailing stop in ATR, 0 = off
* InpBE\_R (1.0) - move the stop to break-even after +R, 0 = off
* InpRiskPct (0.5) - risk per trade, % of balance
* InpMagic - magic number; InpLongs, InpShorts - allowed directions

Example: XAUUSD H1, January 2024 - October 2026, default inputs, 0.5% risk per trade: 428 trades, profit factor 1.40, maximum equity drawdown 7.8% (balance chart attached). A large part of this result comes from the 2024-2026 gold rally; other symbols and periods will differ. H1-H4 timeframes on trending instruments suit the idea best. Past results do not guarantee future results; test on a demo account first.
