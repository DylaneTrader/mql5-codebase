# RSI_Expert

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-09-27T15:47Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21759
- **Fichiers** : `RSI_Expert.mq5`

> An Expert Advisor based on iRSI (Relative Strength Index, RSI).

## Description

**Idea by**: [Aleksey Cherbaev](/en/users/joni999 "Aleksey Cherbaev (Joni999)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

A simple Expert Advisor based on iRSI (Relative Strength Index, RSI).

The trading strategy is simple:

* A BUY position is opened at the intersection of **RSI DOWN level** from bottom up;
* A SELL position is opened at the intersection of **RSI UP level** downwards.

The lot size is fixed and is set in parameters (**Lots**). You can also specify the desired **Stop Loss**, **Take Profit** and **Trailing Stop**.

In the course of signal formation, the indicator can temporarily cross any of the levels (upper or lower), therefore the trading signal is checked at bar #1 and bar #2. Position closure is a bit more interesting - positions are mainly closed when an opposite signal appears. Accordingly, if there are open BUY positions and a SELL signal appears, all BUY positions will be closed and one SELL position will be opened.

You can try different values of **Stop Loss**, **Take Profit** and **Trailing Stop**. Parameters can be disabled by setting their values to "0.0".

USDJPY, M15:

![RSI_Expert](https://c.mql5.com/18/286/RSI_Expert__1.png "RSI_Expert")
