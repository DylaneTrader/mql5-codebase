# EA Close

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T18:39Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22138
- **Fichiers** : `EA_Close.mq5`

> The Expert Advisor based on two oscillators: iCCI (Commodity Channel Index, CCI), iStochastic (Stochastic Oscillator) and one trend iMA (Moving Average, MA) indicator.

## Description

**The author of the idea** - [KLOPKA](/en/users/klopka "KLOPKA (klopka)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The EA only operates only when a new bar appears. It opens a position having the **Lots** volume and sets a stop loss (**Stop Loss**) and a take profit (**Take Profit**) immediately.

It also allows checking iCCI (Commodity Channel Index, CCI), iStochastic (Stochastic Oscillator) and iMA (Moving Average, MA) indicators. The value levels are set for both oscillators: for CCI, this is **CCI Level**, while for STO, these are **STO Level UP** and**STO Level DOWN**, accordingly. MA is compared with Open or Close of the bar #1.

**Trading signals**

BUY:  **CCI** #1 < "-" **CCI Level** AND**STO** #1 < **STO Level DOWN**AND Open #1 > **MA** #1

SELL:  **CCI** #1 > **CCI Level**AND**STO** #1 > **STO Level UP**AND Close #1 < **MA** #1

M15 timeframe

![EA Close USDJPY M15](https://c.mql5.com/18/287/EA_Close_USDJPY_M15__1.png "EA Close USDJPY M15")

![EA Close EURUSD M15](https://c.mql5.com/18/287/EA_Close_EURUSD_M15__1.png "EA Close EURUSD M15")
