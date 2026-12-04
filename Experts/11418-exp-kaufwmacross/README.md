# Exp_KaufWMAcross

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-08-06T15:34Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/11418
- **Fichiers** : `exp_kaufwmacross.mq5`, `tradealgorithms.mqh`, `kaufwmacross.mq5`

> The Exp_KaufWMAcross trading system is based on change of the trend direction displayed by the KaufWMAcross indicator.

## Description

The Exp\_KaufWMAcross trading system is based on change of the trend direction displayed by the [KaufWMAcross](/en/code/11406) indicator.

The signal is formed when a bar is closing if there has been the emergence of the next indicator arrow.

The Expert Advisor requires the compiled file of the indicator KaufWMAcross.ex5. Place it to terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1 The instances of history of deals on the chart.](https://c.mql5.com/18/191/dTesterGraph__1.png "Fig. 1 The instances of history of deals on the chart.")

Fig. 1 The instances of history of deals on the chart.

Testing results for 2013 at GBPUSD H6:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/191/jTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
