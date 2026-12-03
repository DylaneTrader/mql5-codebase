# Exp_3STO

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-19T16:54Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16732
- **Fichiers** : `exp_3sto.mq5`, `TradeAlgorithms.mqh`

> The trading system based on the three Stochastics signals from three different timeframes.

## Description

**Real author:**

Rafael Maia de Amorim

The trading system based on the three Stochastics signals from three different timeframes. The two Stochastics are used to define a trend direction by the Stochastic location relative to a signal line. The third one is used to detect a crossing of the Stochastic and the signal line. The signal is formed when a bar is closing if there is a crossing of a lower-timeframe Stochastic with medium- and higher-timeframe ones by trend.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

Originally this EA has been written in MQL4 and was first published in the [Code Base](/en/code/9017) on 02.07.2009.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/193/jTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2015 on AUDUSD M30, M15, M5:

![Fig. 2. Testing results chart](https://c.mql5.com/18/193/rTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
