# Multi Time Frame Trader

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-11-03T12:33Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19110
- **Fichiers** : `Multi_Time_Frame_Trader.mq5`

> The Expert Advisor trades based on the i-Regr indicator signals.

## Description

**The author of the idea**: [c0d3](/en/users/c0d31 "c0d3 (c0d31)"), **the mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor tracks the signals of the [i-Regr](/en/code/16691 "i-Regr - indicator for MetaTrader 5") indicator on three timeframes M1, M5, H1.

ATTENTION: by default it is assumed that the compiled indicator is available in [data folder]MQL5\Indicators\

The values of the indicator from the H1 timeframe determine the type of position (BUY or SELL) to be opened. In addition, two lower timeframes, M1 and M5, are analyzed:

* To open a BUY position, the price must break the lower indicator line on M1 and M5.
* To open a SELL position, the price must break the upper indicator line on M1 and M5.

![Multi Time Frame Trader](https://c.mql5.com/18/282/Multi_Time_Frame_Trader__1.png "Multi Time Frame Trader")
