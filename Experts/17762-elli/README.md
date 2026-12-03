# Elli

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-22T16:25Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17762
- **Fichiers** : `Elli.mq5`

> The Expert Advisor trades based on the ADX Wilder and Ichimoku Kinko Hyo indicators. Lot is calculated based on risk percentage of margin.

## Description

**Author of idea** — [Iurii Tokman](/en/users/satop "Iurii Tokman (satop)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor is based on the ADX Wilder and Ichimoku Kinko Hyo indicators. Lot is calculated based on risk percentage of margin.

[![](https://c.mql5.com/18/280/1_small__1.gif)](https://c.mql5.com/18/280/1__1.gif "https://c.mql5.com/18/57/1.gif")

Regarding the choice of the timeframe:

The ADX indicator is provided with a separate setting "adx\_timeframe". Its default value is PEROID\_M1.

The Ichimoku indicator does not have timeframe settings — the PERIOD\_H1 timeframe is hard coded for it.

Also, in the trend direction detecting module, the bar Close price of the PERIOD\_H1 timeframe is used:

```
   double sb = iIchimokuGet(CHIKOUSPAN_LINE,0);
   double close=iClose(0,m_symbol.Name(),PERIOD_H1);
   double cf=MathAbs(ts-ks)/m_symbol.Point();
```
