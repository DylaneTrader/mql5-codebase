# Exp_MFI

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-19T17:02Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16856
- **Fichiers** : `Exp_MFI.mq5`, `TradeAlgorithms.mqh`

> The simplest Expert Advisor based on MFI.

## Description

**Real Author:** Khlystov Vladimir

The simplest Expert Advisor based on MFI. Sells at a downward crossing of an oscillator overbought level, buys at an upward crossing of an oscillator oversold level. The entry signal is formed when a bar is closing if the level is crossed.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/279/bTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2015 on AUDUSD H6:

![Fig. 2. Testing results chart](https://c.mql5.com/18/279/iTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
