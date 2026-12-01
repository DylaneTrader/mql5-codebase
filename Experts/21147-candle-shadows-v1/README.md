# Candle shadows v1

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-07-13T15:11Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21147
- **Fichiers** : `Candle_shadows_v1.mq5`

> Candlestick size and shadow analysis. In OnTradeTransaction, opening (DEAL_ENTRY_IN) and closing (DEAL_ENTRY_OUT) the positions are intercepted, as well as closing by Stop loss (DEAL_REASON_SL).

## Description

**Idea by**: [Vlad](/en/users/advotm "Vlad (AdvoTM)").

**MQL5 code by**: [barabashkakvn](/en/users/barabashkakvn).

The EA waits for the candlestick size to become higher than or equal to "**Candle size minimum**" within "**The position can be opened within N minutes**" minutes. At the same time, the "**Length opposite shadow max**" can also be considered (the lower shadow is considered for position Sell, while the upper shadow is considered for position Buy).

![Candle shadows v1 Sell](https://c.mql5.com/18/285/Candle_shadows_v1_Sell__1.png "Candle shadows v1 Sell")

A rule also works here: Only one position can be opened on the current bar. If the last position was closed by Stop Loss (trade DEAL\_ENTRY\_OUT having property DEAL\_REASON\_SL is intercepted in OnTradeTransaction) and there was a loss, then the next position is opened with a "**Factor of reduction of lot at SL**" times smaller lot size.

There are two more interesting position-related parameters: "**Position lives N bars"** - position lifetime is set in bars, followed by closing the position forcedly, and "**Close the profitable position on bar N**" - closing a position on bar N, if such position is profitable.

Oh, I nearly forgot to mention that a position could only be opened within a time interval limited by "**Start hour**" and "**End hour**", and position size mamangement:

* Position volume can be constant (parameter "**Lots**">0, and "**Risk**"==0)
* Position volume is dynamic (parameter "**Lots**"==0, and "**Risk**">0)

Moroever, you can also disable Stop Loss and Take Profit levels and trailing.
