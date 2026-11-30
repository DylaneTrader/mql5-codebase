# EMA LWMA RSI

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2019-01-02T14:39Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23239
- **Fichiers** : `EMA_LWMA_RSI.mq5`

> An Expert Advisor based on two iMA (Moving Average, MA) and iRSI (Relative Strength Index, RSI)

## Description

**Author of the idea** - [Vladimir Khlystov](/en/users/cmillion "Vladimir Khlystov (cmillion)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The Expert Advisor uses two iMA (Moving Average, MA) indicators and one iRSI (Relative Strength Index, RSI). One of the iMAs uses the MODE\_EMA [averaging method](/en/docs/constants/indicatorconstants/enum_ma_method), the second one uses MODE\_LWMA (the averaging method cannot be changed, because the idea of the trading system is exactly in using such methods).

The EA operates at a new bar opening and opens only one position at a time, therefore it is able to work both on hedging and netting accounts.

BUY open signal serves as a SELL close signal and vice versa: Sell open signal serves as a BUY close one.
