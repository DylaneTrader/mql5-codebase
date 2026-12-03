# Multi Arbitration 1.000

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2017-11-03T11:29Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18739
- **Fichiers** : `Multi_Arbitration_1_000.mq5`

> Buy a security (open BUY positions) at a lower price, sell (open SELL positions) at a higher price.

## Description

Buy a security (open BUY positions) at a lower price, sell (open SELL positions) at a higher price.

In version 1.000, the Expert Advisor only trades one symbol (the "**Symbol**" parameter in input parameters).

Basic position opening principle:

* If the profit of all BUY positions is less than the profit of all SELL positions, we can conclude that the current trend is downward, and open SELL.
* If the profit of all SELL positions is less than the profit of all BUY positions, we can conclude that the current trend is upward, and open BUY.

```
      if(profit_buys<profit_sells) // trend down
         m_trade.Buy(m_symbol.LotsMin(),m_symbol.Name());
      else if(profit_sells<profit_buys) // trend up
      m_trade.Sell(m_symbol.LotsMin(),m_symbol.Name());
      else if(profit_buys==0.0 && profit_sells==0.0)
         m_trade.Buy(m_symbol.LotsMin(),m_symbol.Name());
```

Testing results on EURUSD, H4:

![Multi Arbitration 1.000](https://c.mql5.com/18/281/Multi_Arbitration_1_000__1.png "Multi Arbitration 1.000")

During long-term trends, deposit load greatly increases. This problem has not been solved yet.
