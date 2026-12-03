# Equity Drawdown and Daily Loss Guard

- **Catégorie** : Experts
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-12-02T23:50Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80412
- **Fichiers** : `EquityDrawdownGuard.mq5`

> Utility Expert Advisor that closes all open positions when equity falls a set percentage below its peak or when today's loss reaches a limit. It never opens trades.

## Description

This Expert Advisor protects the whole account. It does not open trades; it compares the current equity with two limits and closes every open position when one of them is reached. It works with manual trading and with any other Expert Advisor running on the same account.

The first limit is the drawdown from the highest equity seen since the guard was started. The second limit is the loss since the start of the current server day, measured against the equity at the beginning of that day. The current values and the status are shown in the chart comment.

![](https://c.mql5.com/18/563/cb5_EquityDrawdownGuard.png)

Fig. 1. The guard attached to a EURUSD H1 chart

### Input parameters

* **InpMaxDrawdownPct** - close all positions when equity falls this many percent below its peak; 0 disables the check.
* **InpDailyLossPct** - close all positions when today's loss reaches this many percent of the day-start equity; 0 disables the check.
* **InpStayFlat** - after a stop, keep closing any new position until the next server day.
* **InpMagic** - close only positions with this magic number; 0 means all positions.
* **InpDeviation** - maximum price deviation in points for the closing orders.

### How it works

The check runs on every tick of the chart symbol and once per second on a timer, so the account is watched even when the chart symbol is quiet. When a limit is hit, all positions in scope are closed and the reason is written to the Experts log. After a drawdown stop the equity peak starts again from the current equity.

A new server day resets the daily reference and clears the stopped state. The guard uses floating equity, so open losses count toward both limits. Attach it to one chart only, any symbol and timeframe can be used, and allow algorithmic trading so that it can close positions.
