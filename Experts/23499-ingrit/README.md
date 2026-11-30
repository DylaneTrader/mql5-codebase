# Ingrit

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2019-02-07T08:58Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23499
- **Fichiers** : `Ingrit.mq5`

> Comparing OHLC on timeframe M5

## Description

**Idea by:** [Ingrit](/en/users/ingrit "Ingrit")

**mq5 code by:** [barabashkakvn](/en/users/barabashkakvn)

**BUY opening condition.**

Bar #1 is bearish

Difference between the High price of bar #14 and the Low price of bar #1 exceeds the value of parameter "Step"

```
   if(rates_m5[1].open>rates_m5[1].close)
      if((rates_m5[14].high-rates_m5[1].low)>ExtStep)
        {
         if(!InpReverse)
            m_need_open_buy=true;
         else
            m_need_open_sell=true;
        }

```

**SELL opening condition.**

Bar #1 is bullish

Difference between the High price of bar #14 and the Low price of bar #1 exceeds the value of parameter "Step"

```
   if(rates_m5[1].close>rates_m5[1].open)
      if((rates_m5[1].high-rates_m5[14].low)>ExtStep)
        {
         if(!InpReverse)
            m_need_open_sell=true;
         else
            m_need_open_buy=true;
        }
```

Testing at EURUSD, H1:

![Ingrit](https://c.mql5.com/18/291/2018-12-04_16h46_45__1.png "Ingrit")
