# iMA iStochastic Custom

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2019-02-07T08:46Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23386
- **Fichiers** : `iMA_iStochastic_Custom.mq5`, `Custom_Moving_Average_Levels.mq5`, `Stochastic_Custom.mq5`

> A trading system based on indicators Custom Moving Average Levels and Stochastic Custom

## Description

The EA uses custom indicators [Custom Moving Average Levels](/en/code/18106) and [Stochastic Custom](/en/code/23385).

![iMA iStochastic Custom](https://c.mql5.com/18/290/2018-11-26_14h32_13__1.png "iMA iStochastic Custom")

The EA only operates when a new bar appears. It can be averaged, i.e., open multiple position in the same direction. Exit a position:

* By Stop Loss triggering
* By Take Profit triggering
* By the opposite signal

There is the reverse of trading signals.

Trading signals. Here, ***close[1]*** is the Close price on bar #1, ***ma\_down[1]*** - the value of the Down buffer of indicator **Custom Moving Average Levels** on bar #1, , ***ma\_up[1]*** - the value of the UP buffer of indicator **Custom Moving Average Levels** on bar #1, ***sto\_main[1]*** - the value of the Main buffer of indicator **Stochastic Custom** on bar #1, and ***sto\_signal[1]*** - the value of the Signal buffer of indicator **Stochastic Custom** on bar #1:

```
   if(close[1]<ma_down[1] && (sto_main[1]<Inp_STO_Level2 || sto_signal[1]<Inp_STO_Level2))
     {
      if(!InpReverse)
         m_need_open_sell=true;
      else
         m_need_open_buy=true;
     }
   else if(close[1]>ma_up[1] && (sto_main[1]>Inp_STO_Level1 || sto_signal[1]>Inp_STO_Level1))
     {
      if(!InpReverse)
         m_need_open_buy=true;
      else
         m_need_open_sell=true;
     }
```
