# iMA iSAR EA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2019-02-07T08:46Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23383
- **Fichiers** : `iMA_iSAR_EA.mq5`

> A trading system based on three indicators iMA (Moving Average, MA) and two indicators iRSI (Relative Strength Index, RSI)

## Description

**Idea by:** [Yuri](/en/users/fortrader.ru "Yuri (fortrader.ru)")

**mq5 code by:** [barabashkakvn](/en/users/barabashkakvn)

The EA only operates when a new bar emerges. Trading signals are generated based on the values of three indicators iMA (Moving Average, MA), two indicators iRSI (Relative Strength Index, RSI), and the value of close (all balues are taken for bar #1).

Block for decision making:

```
   if(ma_fast[1]>ma_normal[1] && ma_fast[1]>ma_slow[1] && sar_fast[1]<close[1] && sar_normal[1]<close[1])
      m_need_open_buy=true;
   else if(ma_fast[1]<ma_normal[1] && ma_fast[1]<ma_slow[1] && sar_fast[1]>close[1] && sar_normal[1]>close[1])
      m_need_open_sell=true;
```

Example of opening a BUY position:

![iMA iSAR EA](https://c.mql5.com/18/290/2018-11-26_08h03_38__1.png "iMA iSAR EA")

Trailing is applied to the open position. A BUY opening signal is also a SELL closing signal (first, SELL is closed, and then BUY is opened). We act similarly with the SELL opening signal.
