# Exp_ColorMETRO_XRSX

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-02-09T08:58Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14546
- **Fichiers** : `exp_colormetro_xrsx.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `colormetro_xrsx.mq5`, `xrsx.mq5`

> Trading system using the ColorMETRO_XRSX indicator.

## Description

Trading system using the [ColorMETRO\_XRSX](/en/code/14541) indicator. The signal is formed when a bar is closing if there is change in cloud color.

Place XRSX.ex5 and ColorMETRO\_XRSX.ex5 compiled files to the terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Trade examples on the chart](https://c.mql5.com/18/275/nTesterGraph__1.png "Fig. 1. Trade examples on the chart")

Fig. 1. Trade examples on the chart

Testing results for 2014 at GBPJPY H8:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/275/9TesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
