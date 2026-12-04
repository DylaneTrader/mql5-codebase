# Missing Stop Loss and Take Profit Setter

- **Catégorie** : Experts
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-12-03T09:21Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80434
- **Fichiers** : `MissingStopLossSetter.mq5`

> Utility Expert Advisor that finds open positions without a stop loss or take profit and adds them at a fixed distance in pips from the open price. It never opens or closes trades.

## Description

This Expert Advisor checks the open positions on every tick and every 5 seconds. When a position has no stop loss, a stop loss is placed at the set number of pips from the open price, and when it has no take profit, a take profit is placed in the same way. Stop levels that already exist are never changed.

The check can be limited to the chart symbol or applied to all symbols, and a magic number filter can limit it to manual trades or to the trades of one Expert Advisor. The chart comment shows the settings, the number of positions in scope, the positions still without stops and the number of positions changed since the start.

![](https://c.mql5.com/18/563/cb6_MissingStopLossSetter.png)

Fig. 1. The utility on a EURUSD H1 chart

### Input parameters

* **InpSLPips** - stop loss distance from the open price in pips; 0 means that no stop loss is added.
* **InpTPPips** - take profit distance from the open price in pips; 0 means that no take profit is added.
* **InpAllSymbols** - check the positions of all symbols; when false only the chart symbol is checked.
* **InpMagic** - magic number filter: -1 checks all positions, 0 only manual trades, another value only the trades with that magic number.

### Notes

If the price has already moved past the calculated level, or the level is closer to the price than the stop level of the broker, that level is skipped and the position is checked again later. One pip is 10 points on 3 and 5 digit quotes and 1 point on other symbols. Failed requests are written to the Experts log with the description of the trade server return code.
