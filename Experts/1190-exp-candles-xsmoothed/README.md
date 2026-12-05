# Exp_Candles_XSmoothed

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-12T10:57Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1190
- **Fichiers** : `exp_xcandles_smoothed.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `candles_smoothed.mq5`

> The breakthrough trading system using the Candles_Smoothed indicator.

## Description

The breakthrough trading system using the [Candles\_Smoothed](/en/code/536) indicator. A signal to perform a deal is formed at bar closing if the breakthrough level is higher than high or lower than low of the indicator candlestick.

Place Candles\_Smoothed.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/uTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

 Testing results for 2011 at USDCHF H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/sTesterGraphReport__1.png "Fig. 2. Charts of testing results")

Fig. 2. Chart of testing results
