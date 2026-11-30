# EzoO Trade Manager - break-even and trailing stop for open positions (manual or any EA)

- **Catégorie** : Experts
- **Auteur** : [Vinay Saini](https://www.mql5.com/en/users/ezoobots)
- **Publié** : 2026-11-23T17:34Z
- **Mis à jour** : 2026-11-24T08:04Z
- **Source** : https://www.mql5.com/en/code/79952
- **Fichiers** : `EzoO_Trade_Manager.mq5`

> Moves the stop loss of already open positions (manual or from any EA) to break-even and then trails it by points or ATR. Never opens or closes trades, only moves the SL in your favour.

## Description

![](https://c.mql5.com/18/562/trade_manager__1.png)

EzoO Trade Manager is a small utility Expert Advisor that manages the stop loss of positions that are already open, whether you opened them by hand or another Expert Advisor opened them. It never opens a position and never closes one by itself: it only moves the stop loss, and only in your favour. Take profit is never changed.

Break-even: when a position reaches the profit you set (in points), the stop loss moves to the entry price plus a small locked profit, so the trade can no longer turn into a loss (except gaps/slippage).

Trailing stop: after a second profit level the stop loss follows the price at a fixed distance in points or at a multiple of ATR on the timeframe you choose. A minimum step prevents a modification on every tick, and the stop is never moved backwards.

Safety: the broker's stop level and freeze level are checked before every modification, so the EA does not spam rejected requests. A small panel on the chart shows the settings, the number of managed positions, the number of SL moves and the last action.

Inputs:

- Symbols to manage: only this chart's symbol, or all symbols.

- Magic number: -1 = all positions, 0 = manual trades only, or one EA's magic number.

- Break-even trigger and lock (points, 0 = off).

- Trailing mode (points or ATR), trailing start, distance, ATR timeframe/period/multiple, minimum step.

- Show panel, panel colour.

Attach it to any chart. With 'all symbols' one chart is enough to manage the whole account. Points are the symbol's points (for gold with 2 digits, 100 points = 1.00).
