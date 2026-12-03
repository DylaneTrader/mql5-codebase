# Ivan

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2017-03-22T16:20Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17706
- **Fichiers** : `Ivan.mq5`

> Lot calculation based on the risk value as a percentage of free margin.

## Description

**Input parameters**

![ivan 1.004 inputs](https://c.mql5.com/18/280/ivan_1_004_inputs__1.png "ivan 1.004 inputs")

* Stop Loss — the Stop Loss price level
* % risk — percentage of risk per trade based on the free margin
* Reverse Level CCI(100) — the value of the CCI(100) indicator, crossing which means a position reverse signal
* Global Signal Level CCI(100) — the value of the CCI(100) indicator, crossing which means a position opening signal
* Minimum distance from the price to stop loss (in pips) — the minimum distance between the current price and the calculated Stop Loss level
* Trailing Step (in pips) — trailing step

Various levels can be tested in the Strategy Tester to see what levels perform best. I recommend optimizing the EA in the "OHLC" mode, and then run a selected version in a single test in the "Every tick" or "Every tick based on real ticks" mode.

![Ivan 1.004 USDJPY, M15, period from 2016.01.01 to 2017.02.13](https://c.mql5.com/18/280/2017-02-26_09h10_49__1.png "Ivan 1.004 USDJPY, M15, period from 2016.01.01 to 2017.02.13")
