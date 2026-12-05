# Exp_MA_Rounding_Channel

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-13T10:55Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1216
- **Fichiers** : `exp_ma_rounding_channel.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `ma_rounding_channel.mq5`

> The breakthrough trading system using the MA_Rounding_Channel indicator.

## Description

The breakthrough trading system using the [MA\_Rounding\_Channel](/en/code/1212) indicator is realized in this Expert Advisor. A signal to perform a deal is formed at bar closing if there is breakthrough on price of the upper or lower boundary of the indicator channel.

Place MA\_Rounding\_Channel.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/qTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

Testing results for 2011 at UDSCHF H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/jTesterGraphReport__1.png "Fig. 2. Charts of testing results")

Fig. 2. Chart of testing results
