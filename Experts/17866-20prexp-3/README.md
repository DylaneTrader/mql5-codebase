# 20PRExp-3

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-22T16:35Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17866
- **Fichiers** : `20PRExp-3.mq5`

> Intraday volatility breakthrough system. The Parabolic SAR indicator is used.

## Description

**Author of the idea** — [Sergey](https://www.mql5.com/en/users/sergey2005tr "Sergey (Sergey2005TR)"), **author of the MQL5 code** — [barabashkakvn](https://www.mql5.com/en/users/barabashkakvn "https://www.mql5.com/en/users/barabashkakvn").

The 20PRExp-3 Expert Advisor is based on the intraday volatility breakthrough system. It additionally uses volume filters and the Parabolic SAR indicator. Exit strategy: using a trailing stop.

Recommended period: M5.

The Expert Advisor draws and moves horizontal lines at the following levels:

* ‌"**MLP**" — at the **High** price of the bar with the "0" index on the PERIOD\_D1 timeframe.
* "**MLM**" — at the **Low** price of the bar with the "0" index on the PERIOD\_D1 timeframe.
* "**MidL**" — at the average price ("**MLP**"+"**MLM**")/2.

Testing on EURUSD, M5 from 2016.06.01 to 2017.03.14:

![20PRExp-3](https://c.mql5.com/18/193/20PRExp-3__1.png "20PRExp-3")‌
