# Exp_MBKAsctrend3

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-01-23T15:54Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1459
- **Fichiers** : `exp_mbkasctrend3.mq5`, `tradealgorithms.mqh`, `mbkasctrend3.mq5`

> The Expert Advisor drawn on the principle of the semaphore, signal MBKAsctrend3 indicator.

## Description

The Exp\_MBKAsctrend3 trading system based on changes of the trend direction displayed by the [MBKAsctrend3](/en/code/775) indicator. A signal to perform a deal is formed at bar closing when the next indicator arrow appears.

Place MBKAsctrend3.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

The Expert Advisor provides a possibility to display the indicator used in the current chart directly from the Expert Advisor. There is no need to install the indicator on the chart manually. This is quite convenient, as the indicator is displayed in the chart automatically after the Expert Advisor is installed in the chart. This indicator always has input parameters identical to the Expert Advisor's input parameters. The indicator is present in the chart only if it coincides with the chart's timeframe!

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/259/sTesterGraph__2.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

Testing results for 2011 at USDCHFH4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/qTesterGraphReport__6.png "Fig. 2. Chart of testing results")

**Fig. 2. Chart of testing results**
