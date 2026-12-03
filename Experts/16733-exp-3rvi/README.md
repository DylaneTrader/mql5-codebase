# Exp_3RVI

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-19T16:54Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16733
- **Fichiers** : `exp_3rvi.mq5`, `tradealgorithms.mqh`

> The trading system based on the three RVI oscillator signals from three different timeframes.

## Description

**Real author:** Rafael Maia de Amorim

The trading system based on the three RVI oscillator signals from three different timeframes. The two oscillators are used to define a trend direction by the oscillator location relative to a signal line. The third one is used to detect a crossing of the indicator and the signal line. The signal is formed when a bar is closing if there is a crossing of a lower-timeframe oscillator with medium- and higher-timeframe ones by trend.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/193/vTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2015 at EURUSD M30, M15, M5:

![Fig. 2. Testing results chart](https://c.mql5.com/18/193/mTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
