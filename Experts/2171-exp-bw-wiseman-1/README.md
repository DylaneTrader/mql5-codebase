# Exp_BW-wiseMan-1

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-03-25T15:35Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2171
- **Fichiers** : `exp_bw-wiseman-1.mq5`, `tradealgorithms.mqh`, `bw-wiseman-1.mq5`

> A trading system using the BW-wiseMan-1 semaphore signal indicator.

## Description

A trading system using the [BW-wiseMan-1](/en/code/2163) semaphore signal indicator.

Trade decisions are made when colored diamonds appear. Their direction is selected depending on the value of the Expert Advisor input parameter.

```
input bool retrogradely=true;  // Run against trend
```

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [TradeAlgorithms](/en/code/1578).

The generated Expert Advisor requires the compiled file of the indicator BW-wiseMan-1.ex5. Place it to terminal\_data\_folder\MQL5\Indicators.

![Fig. 1 The instances of history of deals on the chart.](https://c.mql5.com/18/187/jTesterGraph.png "Fig. 1 The instances of history of deals on the chart.")

Fig. 1 The instances of history of deals on the chart

Testing results for 2013 at GBPUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/187/8TesterGraphReport.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
