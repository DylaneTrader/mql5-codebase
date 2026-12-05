# Exp_GG-RSI-CCI

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-19T11:17Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1253
- **Fichiers** : `exp_gg-rsi-cci.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `gg-rsi-cci.mq5`

> The Expert Advisor using the GG-RSI-CCI signal indicator.

## Description

Trading system using the [GG-RSI-CCI](/en/code/1243) signal indicator. A signal to perform a deal is formed at bar closing when the bar changes color from red to green or blue. Exit from the deals is performed either by a pending order, or by bar color changing.

Place GG-RSI-CCI.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/3TesterGraph__5.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

Testing results for 2011 at AUDUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/8TesterGraphReport__3.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
