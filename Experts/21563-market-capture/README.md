# Market Capture

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-09-27T16:15Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21563
- **Fichiers** : `Market_Capture.mq5`

> A scalping Expert Advisor based on the "Market Capture" strategy.

## Description

**Idea by**: [alex](/en/users/alex122 "alex (alex122)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

Attention: The Expert Advisor is designed for testing in the MetaTrader 5 terminal, not for real trading!

### Strategy

* At the zero bar, it opens SELL #1 at a market price.
* If the price moves up, it opens a market position BUY #1 at a grid step distance from SELL #1.
* If the price moves higher, it opens a market position BUY #2 at a grid step distance from the previous BUY #1 position.
* If the price moves down below the BUY # position level, it opens SELL #2 at a grid step distance, and so on. A similar sequence applies for a downward movement.

### Input Parameters

* Buy trading: true = enabled, false = disabled;
* Sell trading: true = enabled, false = disabled;
* Whether to use the function of closing by equity: true, false;
* Whether to close by equity in drawdown: true, false;
* Position volume;
* Take Profit;
* Distance between positions (minimum);
* Equity increase percent to close loss-making positions;
* Equity fall percent to close loss-making positions;
* Number of loss-making positions to close upon equity growth;
* Number of loss-making positions to close upon equity fall.

![Market Capture 8 2](https://c.mql5.com/18/286/Market_Capture_8_2__1.png "Market Capture 8 2")
