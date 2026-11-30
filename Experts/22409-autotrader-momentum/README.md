# Autotrader Momentum

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T18:03Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22409
- **Fichiers** : `Autotrader_Momentum.mq5`

> The Expert Advisor compares Close prices

## Description

**The author of the idea** - [Collector](/en/users/collector "Collector (Collector)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The EA works on netting and hedging accounts. Trading signals are checked only when a new bar appears, while trailing works constantly. When opening a position, a stop loss (**Stop Loss**) and take profit (**Take Profit**) are placed immediately.

To disable stop loss, take profit or trailing, simply set **Stop Loss**, **Take Profit** or **Trailing Stop** to "0.0".

Position opening signals - comparing Close price on the current bar #**Current bar** with the one on the compared bar #**Comparable bar**:

* BUY open signal: Close #**Current bar** > Close #**Comparable bar**
* SELL open signal: Close #**Current bar** < Close #**Comparable bar**

BUY open signal is also SELL close one, while SELL open signal also serves as BUY close one. A previous position is closed first, and a new one is opened afterwards.
