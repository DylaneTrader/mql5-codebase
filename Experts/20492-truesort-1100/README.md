# TrueSort_1100

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-06T14:40Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20492
- **Fichiers** : `TrueSort_1100.mq5`

> The Expert Advisor waits when the lines of MA(10), MA(20), MA(50), MA(100) and MA(200) get arranged one above the other (or one below the other).

## Description

**The author of the idea**: [MaxBau](/en/users/maxbau "MaxBau (MaxBau)").

**The MQL5 code author**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The Expert Advisor compares the values of five Moving Averages (with period 10, 20, 50, 100 and 200). When the lines of all five indicators get arranged one above the other:

* MA(10) > MA(20) > MA(50) > MA(100) > MA(200) - we have a signal to open a BUY position,

if the indicators are one under the other:

* MA(10) < MA(20) < MA(50) < MA(100) < MA(200) - we have a signal to open a SELL position.

The value of the ADX indicator is additionally checked: if ADX is below 20, BUY and SELL opening signals are ignored.

The EA has been tested in the "Every Tick" mode on two timeframes: H1 and D1. The following settings were used on H1: Stop Loss = 30, TakeProfit = 90. Settings on D1: Stop Loss = 50, TakeProfit = 150.

EURJPY,H1 StopLoss 30 TakeProfit 90:

![EURJPY,H1 StopLoss 30 TakeProfit 90](https://c.mql5.com/18/283/TrueSort_1100_EURJPY_H1_SL30_TP90__1.png "EURJPY,H1 StopLoss 30 TakeProfit 90")

USDJPY,H1 StopLoss 30 TakeProfit 90:

![USDJPY,H1 StopLoss 30 TakeProfit 90](https://c.mql5.com/18/283/TrueSort_1100_USDJPY_H1_SL30_TP90__1.png "USDJPY,H1 StopLoss 30 TakeProfit 90")

EURGPB,D1 StopLoss 50 TakeProfit 150:

![EURGPB,D1 StopLoss 50 TakeProfit 150](https://c.mql5.com/18/283/TrueSort_1100_EURGPB_D1_SL_50_TP_150__1.png "EURGPB,D1 StopLoss 50 TakeProfit 150")

EURUSD,D1 StopLoss 50 TakeProfit 150:

![EURUSD,D1 StopLoss 50 TakeProfit 150](https://c.mql5.com/18/283/TrueSort_1100_EURUSD_D1_SL_50_TP_150__1.png "EURUSD,D1 StopLoss 50 TakeProfit 150")
