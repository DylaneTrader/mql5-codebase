# Break-Even Stop Mover with Locked Profit

- **Catégorie** : Experts
- **Auteur** : [Saad Ferdi](https://www.mql5.com/en/users/saadbig02)
- **Publié** : 2026-11-26T07:42Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79985
- **Fichiers** : `Break_Even_Manager.mq5`

> Moves the stop loss of open positions to break-even plus a small locked profit once they reach a profit trigger. Works on manual trades and on trades from any other EA (magic filter). Never opens or closes trades and never moves a stop backwards.

## Description

**Break-Even Stop Mover** is a small Expert Advisor that protects open positions. When a position on the chart symbol reaches *InpTrigger* points of profit, it moves the stop loss to the entry price plus *InpLock* points. From then on the trade can no longer turn into a loss (except for gaps and slippage).

It manages positions that are already open: manual trades, trades opened from the phone, or trades from any other Expert Advisor. It never opens or closes a trade.

![](https://c.mql5.com/18/562/break_even_mover_diagram__1.png)

### How it works

* Checks the positions of the chart symbol on every tick and once per second (timer).
* Profit is measured in points from the open price, at the price the position would close at (Bid for buys, Ask for sells).
* The new stop is only set if it is better than the current one, so it never moves a stop backwards. A position that already has a stop at or beyond break-even is left alone.
* Respects the symbol's stop level (SYMBOL\_TRADE\_STOPS\_LEVEL) and freeze level (SYMBOL\_TRADE\_FREEZE\_LEVEL). The take profit is kept unchanged.
* If the broker rejects a modification, the position is paused for *InpRetrySec* seconds before the next attempt, so the log is not flooded.
* A three-line status on the chart shows the settings, how many positions are managed and at break-even, and the last action.

### Inputs

* **InpTrigger** (200) - profit in points that triggers the move.
* **InpLock** (20) - points of profit locked beyond the entry price (must be smaller than the trigger).
* **InpMagic** (-1) - -1 = all positions, 0 = manual trades only, any other value = one EA's magic number.
* **InpRetrySec** (60) - pause after a broker rejection.
* **InpPanel** (true) - show the status lines.

### Notes

* Distances are in points of the symbol. On XAUUSD with 2 digits, 100 points = 1.00 USD of price; on EURUSD with 5 digits, 10 points = 1 pip.
* Attach it to one chart per symbol you want to protect, and allow Algo Trading.
* The picture is an illustration of the rule, not a trading result.
* A version with trailing stop (points or ATR), partial close, initial SL/TP and all-symbol management is available in the Market as Stop Pilot Trade Manager.
