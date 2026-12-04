# Exp_TrendContinuation

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-03-22T05:31Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1596
- **Fichiers** : `exp_trendcontinuation.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `trendcontinuation.mq5`

> The Expert Advisor using the TrendContinuation trend indicator.

## Description

The Expert Advisor using the [TrendContinuation](/en/code/1579) trend indicator. The signal is formed when a bar is closing if there is change of direction of the indicator defined by change of color.

Place TrendContinuation.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

It should be considered that TradeAlgorithms.mqh library file is designed to use Expert Advisors by brokers who offer **nonzero spread** and ability to set Stop Loss and Take Profit **simultaneously opening** a position. Other variants of this library can be downloaded from [https://www.mql5.com/en/code/1578](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals in the chart.](https://c.mql5.com/18/259/kTesterGraph__1.png "Fig. 1. The instances of history of deals in the chart.")

Fig. 1. The instances of history of deals in the chart

 Testing results for 2011 at EURUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/lTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
