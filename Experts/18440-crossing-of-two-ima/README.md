# Crossing of two iMA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-08-10T10:36Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18440
- **Fichiers** : `Crossing_of_two_iMA.mq5`, `Custom_Moving_Average_Input_Color.mq5`

> Crossover of two iMAs (Moving Averages), one more iMA (Moving Average) is used as the filter. Lot: manual or risk percent of balance. Stop, Market or Limit orders. The EA also sets Stop Loss, Take Profit, Trailing Stop.

## Description

**The author of the idea**: [ITM7](/en/users/itm7 "ITM7 (ITM7)") (inspired by [Requests & Ideas (MQL5 only!)](/en/forum/189685))

**MQL5 code author**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

**Added:**

The call to iMA has been replaced by a call to iCustom [Custom Moving Average Input Color](/en/code/19864 "Custom Moving Average Input Color - indicator for MetaTrader 5"). In the tester (in the visual mode) or when attached to a chart, the EA visualizes the Moving Average indicators in different colors:

![Crossing of two iMA](https://c.mql5.com/18/193/Crossing_of_two_iMA__2.png "Crossing of two iMA")

Crossover of two iMAs (Moving Averages), one more iMA (Moving Average) is used as the filter.

Position **Lot** calculation: manually or risk percent of balance.

Trading method: Stop, Market or Limit orders. The EA also sets Stop Loss, Take Profit, Trailing Stop.

**Input parameters: (additions are highlighted)**

* "Parameters of the first Moving Average"
  + Period of the first Moving Average
  + Shift of the first Moving Average
  + Method of the first Moving Average
  + Color of the first Moving Average
* "Parameters of the second Moving Average"
  + Period of the second Moving Average
  + Shift of the second Moving Average
  + Method of the second Moving Average
  + Color of the second Moving Average
* "Parameters of the Third Moving Average"
  + Third indicator Moving Average - filter
  + Period of the third Moving Average
  + Shift of the third Moving Average
  + Method of the third Moving Average
  + Color of the third Moving Average
* "Parameters of Money Management"
  + true -> lot is manual, false -> percentage of risk from balance
  + Lots (use only if lot size is manual)
* "Parameters of trading"
  + Risk in percent for a deal from balance
  + (in pips) <0 -> Stop orders, =0 -> Market, >0 -> Limit orders
  + Stop Loss (in pips)
  + Take Profit (in pips)
  + Trailing Stop ("0" -> not trailing)
  + Trailing Step (use if Trailing Stop >0)
  + Magic number
  + Slippage
