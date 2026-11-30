# Plateau

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2019-02-07T09:02Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23556
- **Fichiers** : `Plateau.mq5`

> The EA uses two indicators iMA (Moving Average, MA), Fast and Slow, and one indicator iBands (Bollinger Bands, BB).

## Description

**Idea by:** [Scriptor](/en/users/scriptor "Scriptor")

**mq5 code by:** [barabashkakvn](/en/users/barabashkakvn)

The EA refers to the data of two indicators iMA (Moving Average, MA), Fast and Slow, and of one indicator iBands (Bollinger Bands, BB). The indicators work on the current symbol and on the current timeframe.

Trailing the positions and trading signals are generated only when a new bar appears. You can also reverse trading signals (parameter **Reverse**, variable ***InpReverse*** in the code) and close positions opposite to the trading signal (parameter **Close opposite**, variable ***InpCloseOpposite*** in the code).

Block of trading signals:

```
   if(ma_fast[2]<ma_slow[2] && ma_fast[1]>ma_slow[1] && close[1]<bands_lower[1])
     {
      if(!InpReverse)
         m_need_open_buy=true;
      else
         m_need_open_sell=true;
     }
   if(ma_fast[2]>ma_slow[2] && ma_fast[1]<ma_slow[1] && close[1]>bands_lower[1])
     {
      if(!InpReverse)
         m_need_open_sell=true;
      else
         m_need_open_buy=true;
     }
```

EURUSD, H1:

![Plateau](https://c.mql5.com/18/291/2018-12-07_13h59_52__1.png "Plateau")
