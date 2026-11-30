# Open Close

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-11-20T12:45Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23090
- **Fichiers** : `Open_Close.mq5`

> Another variation of the strategy based on the current candle being higher or lower than the previous one

## Description

**The author of the idea** - [Ilnaz](/en/users/zan "Ilnaz (zan)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The EA analyzes candles #1 and #2.

Example of opening and closing for SELL

![](https://c.mql5.com/18/290/2018-11-06_17h17_21__1.png)

Open conditions - there is no a single position on the market

```
      //--- buy
      if((rates[1].open>rates[2].open) && (rates[1].close<rates[2].close))
        {
         double lot=TradeSizeOptimized();
         OpenBuy(lot,0.0,0.0);
         return;
        }
      //--- sell
      if((rates[1].open<rates[2].open) && (rates[1].close>rates[2].close))
        {
         double lot=TradeSizeOptimized();
         OpenSell(lot,0.0,0.0);
         return;
        }
```

If there is an open position, check the close condition

```
      if(rates[1].open<rates[2].open && (rates[1].close<rates[2].close))
        {
         ClosePositions(POSITION_TYPE_BUY);
         return;
        }
      if(rates[1].open>rates[2].open && (rates[1].close>rates[2].close))
        {
         ClosePositions(POSITION_TYPE_SELL);
         return;
        }
```
