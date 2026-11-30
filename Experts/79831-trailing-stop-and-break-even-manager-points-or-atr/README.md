# Trailing Stop and Break-Even Manager (points or ATR)

- **Catégorie** : Experts
- **Auteur** : [Gilberto Cardona Velez](https://www.mql5.com/en/users/futurostrader)
- **Publié** : 2026-11-20T11:07Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79831
- **Fichiers** : `Lab_Trailing_BreakEven.mq5`

> Utility EA that moves the stop loss of positions you already have open: break-even with locked profit and trailing stop in points or ATR. It never opens trades.

## Description

This utility manages the stop loss of positions that are already open, whether you opened them by hand or with another Expert Advisor. It never opens or closes trades by itself: it only moves the stop loss, and only in your favour.

![](https://c.mql5.com/18/562/trailing_breakeven__1.png)

**What it does**

1. **Break-even:** when a position reaches the profit you choose (in points), the stop moves to the entry price plus a small locked profit.
2. **Trailing stop:** after a second profit level, the stop follows the price at a fixed distance in points or at a multiple of ATR.
3. The stop is never moved backwards, it only changes when it improves by at least the minimum step, and it respects the broker's minimum stop distance.

**Inputs**

* Break-even trigger and locked profit (points; trigger 0 = off)
* Trailing mode: off, fixed points or ATR multiple
* Trailing start, distance, ATR multiple, ATR period and timeframe
* Minimum step to move the stop
* Positions to manage: this chart's symbol or all symbols
* Magic number filter (-1 = any, 0 = manual trades only)
* Status panel on the chart

**How to use it**

Attach it to any chart and enable Algo Trading. It checks the positions every second and on every tick. If the broker rejects a change (for example, market closed), it waits 60 seconds before trying again. Test it on a demo account first.

*Not financial advice. Past results do not guarantee future results.*
