# Nova

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-11-03T12:38Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19218
- **Fichiers** : `Nova.mq5`

> The Expert Advisor checks the direction in which the price has been moving for the last 10 seconds, and opens a position in accordance with the movement. The EA sets Stop Loss and Take Profit.

## Description

**The author of the idea**: [Vit](/en/users/hust "Vit (Hust)"), **the mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

### Input Parameters

* **N-seconds ago** - the number of seconds to record price movement.
* **Step (in pips)** - step value.
* **Lots** - position volume.
* **Stop Loss (in pips)** - Stop Loss value.
* **Take Profit (in pips)** - Take Profit value.
* **Coefficient, if the stop-loss is triggered** - lot increase ratio after the stop loss.

The Expert Advisor analyzes the last '**N-seconds ago**' seconds and compares with the current price.

The Expert Advisor monitors triggering of Stop Loss and Take Profit by using the excellent enumeration [ENUM\_DEAL\_REASON](/en/docs/constants/tradingconstants/dealproperties#enum_deal_reason):

| Identifier | Description |
| --- | --- |
| \*\*\* |  |
| DEAL\_REASON\_SL | The deal was executed as a result of Stop Loss activation |
| DEAL\_REASON\_TP | The deal was executed as a result of Take Profit activation |
| \*\*\* |  |

If Stop Loss has triggered, the lot of the next position will be increased in accordance with the '**Coefficient, if the stop-loss is triggered**' parameter.

### Position Opening Rules

* **BUY** - bar #1 must be bullish (Close > Open) and the current price must be higher than the price '**N-seconds ago**' by '**Step**'.
* **SELL** - bar #1 must be bearish (Close < Open) and the current price must be lower than the price '**N-seconds ago**' by '**Step**'.
