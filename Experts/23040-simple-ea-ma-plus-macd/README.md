# Simple EA MA plus MACD

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-11-20T12:48Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23040
- **Fichiers** : `Simple_EA_MA_plus_MACD.mq5`

> Brief description

## Description

**Author of the idea** - [Vladimir Khlystov](/en/users/cmillion "Vladimir Khlystov (cmillion)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

This is a simple Expert Advisor using two indicators: iMA (Moving Average, MA) and iMACD (Moving Average Convergence/Divergence, MACD). The EA opens only one position at a time, therefore it is able to work both on hedging and netting accounts.

First, the indicator looks for a signal bar: when a new bar (#0) appears, check if MACD indicator in bar #1 crosses the zero line. A crossing means a signal bar has been found. Sample signal SELL bar:

![Signal "SELL" bar](https://c.mql5.com/18/290/2018-11-03_13h18_22__1.png "Signal \"SELL\" bar")

As soon as a signal bar is found, remember High and Low prices of a signal bar and wait till the price breaks through one of the prices. In case of a SELL bar: if the price breaks through Low, open SELL,

![Open SELL](https://c.mql5.com/18/290/2018-11-03_13h19_03__1.png "Open SELL")

if the price breaks through High, reset the SELL signal.
