# EMA_WMA v2

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2018-06-06T14:40Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20493
- **Fichiers** : `EMA_WMA_v2.mq5`

> EMA_WMA - Expert Advisor for MetaTrader 5. Intersection of two iMA (MA). Position trailing.

## Description

This EA is a further development of the first [EMA\_WMA](/en/code/17056 "EMA_WMA - Expert Advisor for MetaTrader 5") version.

The position trailing function has been added in version 2.

Use two lines — WMA 8 and EMA 28.

* When WMA crosses EMA from below — open upward position.
* When WMA crosses EMA from above — open downward position.

Once the position is opened, set orders: Take Profit 50 points (from Open), Stop Loss 50 points (from Open + spread).

### Tips

* Trade using a fixed deposit size — 10% with a leverage of (1:100).
* The system is not suitable for all currency pairs.
* If the trend reversed and WMA crossed EMA in the direction opposite to the opened position — open a position in the direction of the trend, while closing the previous one (of course, the old orders should be deleted and new ones should be placed).

### Input Values

* **EMA: averaging period** - EMA parameter;
* **WMA: averaging period** - WMA parameter;
* **StopLoss** - stop loss value;
* **TakeProfit** - take profit value;
* **Trailing Stop** - trailing stop value;
* **Trailing Step** - trailing step value
* **Risk** - risk value used for position sizing.
