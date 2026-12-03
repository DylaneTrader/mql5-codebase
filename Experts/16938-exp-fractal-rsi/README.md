# Exp_Fractal_RSI

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-26T09:04Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16938
- **Fichiers** : `Exp_Fractal_RSI.mq5`, `TradeAlgorithms.mqh`, `Fractal_RSI.mq5`

> The simplest EA based on the fractal RSI.

## Description

**Real Author:** Vladimir Khlystov

The simplest EA based on the [fractal RSI](/en/code/16929). Sells at downward crossing of oscillator overbought level, buys at the upward crossing of oscillator oversold level. The signal is formed when a bar is closing if there is crossing of the level.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/279/uTesterGraph__3.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2015 on AUDUSD H1:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/279/dTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
