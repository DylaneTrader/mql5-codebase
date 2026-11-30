# Risk Lot Line: lot size from a draggable stop loss

- **Catégorie** : Experts
- **Auteur** : [Bayram Erhan Partal](https://www.mql5.com/en/users/eropar)
- **Publié** : 2026-11-24T09:06Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79986
- **Fichiers** : `RiskLotLine.mq5`

> Drag a stop-loss line and read the lot size for your risk. The loss per lot comes from OrderCalcProfit, so the size is right on metals, indices and cross pairs. Shows the real risk after rounding, the margin and an R-multiple take profit. Places no orders.

## Description

A common way to size a position is risk divided by stop distance times tick value. On forex majors that usually works. On some brokers' metal and index CFDs, or on symbols quoted in a currency other than your account currency, the reported tick value can be stale or set for a different contract, and the lot comes out wrong without any warning.

This utility asks the trade server instead. It calls OrderCalcProfit for one lot from your entry to your stop, so contract size, quote currency and account currency are all handled by the same function the terminal uses for real orders. Then it divides your risk by that loss and rounds down to the symbol's volume step.

![](https://c.mql5.com/18/562/2423277329455.png)

XAUUSD H1: 100 USD risk, stop 1678 points away, 0.05 lots, take profit at 2R

**How to use it**

Attach it to a chart. A red line appears below the price: that is your stop. Drag it. Below the price means a buy (entry at Ask), above means a sell (entry at Bid). The panel updates while you drag and on every tick.

**What the panel shows**

* Direction, entry and stop price, and the distance in points
* Lots: the largest size that stays within your risk, rounded down to the volume step
* At risk: the money you really lose at the stop with that rounded size, which is usually a little less than what you asked for
* Loss per 1 lot from entry to stop, so you can check the number yourself
* Margin for that size from OrderCalcMargin
* Take profit at your R multiple, drawn as a dashed green line, with the money it would make

If even the minimum lot risks more than you asked, the size and the risk turn orange and the panel says so.

**Input parameters**

* **Risk is measured as**: % of balance, % of equity, or a fixed amount in the account currency.
* **Risk**: the percent or the amount.
* **Take-profit at R multiple**: 2 means the target is twice the stop distance. 0 hides it.
* **First SL distance**: where the line starts, in % of the price.
* **Colours, panel corner, font size**: for dark and light charts.

**Notes**

It is an Expert Advisor only because MetaTrader 5 does not allow OrderCalcProfit inside indicators (error 4014). It never opens, changes or closes a trade. It runs on demo and live accounts; on a chart that already has an EA, open a second chart of the same symbol. Spread and commission are not part of the loss at the stop. Removing it deletes its objects; changing the timeframe or the inputs keeps your stop line where you left it.
