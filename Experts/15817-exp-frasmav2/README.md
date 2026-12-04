# Exp_FRASMAv2

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-07-20T14:42Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15817
- **Fichiers** : `exp_frasmav2.mq5`, `TradeAlgorithms.mqh`, `FRASMAv2.mq5`

> The Exp_FRASMAv2 Expert Advisor is based on change in color of the FRASMAv2 moving average.

## Description

The Exp\_FRASMAv2 Expert Advisor is based on change in color of the [FRASMAv2](/en/code/15810) moving average. The signal is formed when a bar is closing if there is change in color of the indicator line.

This Expert Advisor requires the compiled indicator file FRASMAv2.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. The instances of history of deals on the chart.](https://c.mql5.com/18/277/8TesterGraph__1.png "Fig.1. The instances of history of deals on the chart.")

Fig.1. The instances of history of deals on the chart.

Testing results for 2015 on EURJPY H12:

![Fig.2. Testing results chart](https://c.mql5.com/18/277/eTesterGraphReport__3.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
