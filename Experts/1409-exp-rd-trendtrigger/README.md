# Exp_RD-TrendTrigger

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-01-16T15:39Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1409
- **Fichiers** : `exp_rd-trendtrigger.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `rd-trendtrigger.mq5`

> The Exp_RD-TrendTrigger trading system is based on change of the trend direction displayed by the RD-TrendTrigger oscillator.

## Description

The Exp\_RD-TrendTrigger trading system is based on changes of the trend direction displayed by the [RD-TrendTrigger](/en/code/1387) indicator.

A signal to perform a deal is formed at bar closing, when there are two variants of the trading signals to make deals depending on the value of the input variable of the Mode Expert Advisor (the algorithm to enter the market):

1. Change of the oscillator direction;
2. The breakthrough of the oscillator levels defined by the input parameters of the Expert Advisor:

   ```
   input int HighLevel=+50;
   input int LowLevel=-50;
   ```

Place RD-TrendTrigger.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/186/kTesterGraph.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

Testing results for 2011 at XAUUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/186/oTesterGraphReport.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
