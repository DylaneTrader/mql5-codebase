# MACD Cleaner

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2019-01-02T14:27Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23325
- **Fichiers** : `MACD_Cleaner.mq5`

> An Expert Advisor based on the iMACD indicator (Moving Average Convergence/Divergence, MACD)

## Description

**Idea by** [Artem Titarenko](/en/users/statbars "Artem Titarenko (StatBars)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The Expert Advisor trades using the iMACD (Moving Average  Convergence/Divergence, MACD) indicator signals.

Signal generation rules:

```
   if(macd_main[3]>=macd_main[2] && macd_main[2]>=macd_main[1])
      m_need_open_buy=true;
   if(macd_main[3]<=macd_main[2] && macd_main[2]<=macd_main[1])
      m_need_open_sell=true;
```

The EA only operates when a new bar appears (this applies both to trailing and signal generation).

![MACD Cleaner](https://c.mql5.com/18/290/EURUSDM5__1.png "MACD Cleaner")
