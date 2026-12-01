# TST

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T11:09Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20721
- **Fichiers** : `TST.mq5`

> The Expert Advisor does not use any indicators. It only uses the current price and the OHLC of zero bar.

## Description

**Idea by**: [Iurii Tokman](/en/users/satop "Iurii Tokman (satop)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The EA does not use any indicators - only the current price and the OHLC of zero bar (the rightmost bar in the chart).

Working algorithm: As soon as the price rolls down from the High at the **Rollback rate** distance and we are within the new bar - it is a signal to open a BUY position; if the price moves above the Low at the **Rollback rate** distance and we are within the new bar - it is a signal to open a SELL position.

In the parameters, you can enable trailing and reversing signals for opening positions.

### Inputs

* **Lots** - position volume;
* **Stop Loss** - Stop Loss;
* **Take Profit** - Take Profit;
* **Trailing Stop** - trailing;
* **Trailing Step** - trailing step;
* **Timeframe** - timeframe, from which OHLC and bar opening time are taken;
* **Rollback rate** - rollback from the price;
* **Reverse signal** - reverse flag of signals for opening positions;
* **magic number** - unique identifier for the EA.

Test results (parameter "Balance max") for all symbols on D1 in the "Every tick based on real ticks" from 2018.01.01 to 2018.05.10:

![TST test](https://c.mql5.com/18/284/2018-05-11_17h19_02__1.png "TST test")
