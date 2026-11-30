# Three timeframes

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2019-02-07T08:49Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23431
- **Fichiers** : `Three_timeframes.mq5`

> Three indicators from different timeframes: iMACD (Moving Average Convergence/Divergence, MACD), iAlligator (Alligator), and iRSI (Relative Strength Index, RSI)

## Description

**Idea by:** [Zaur](/en/users/red.cloud "Zaur (Red.Cloud)")

**mq5 code by:** [barabashkakvn](/en/users/barabashkakvn)

The EA works with indicators on different timeframes:

* iMACD (Moving Average Convergence/Divergence, MACD) - PERIOD\_M5
* iAlligator (Alligator) - PERIOD\_H4
* iRSI (Relative Strength Index, RSI) - PERIOD\_H1

MACD gives a signal, RSI checks the overbought/oversold level, and Alligator checks the trend.

Position may only be opened, if there are no open positions and if the EA is within the allowed time interval. The time interval is managed by parameters "Use time control," "Start hour," and "End hour."

![Three timeframes](https://c.mql5.com/18/290/2018-11-28_11h50_53__1.png "Three timeframes")
