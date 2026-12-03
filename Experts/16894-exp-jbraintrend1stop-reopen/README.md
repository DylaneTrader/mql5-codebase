# Exp_JBrainTrend1Stop_ReOpen

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-19T17:09Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16894
- **Fichiers** : `Exp_JBrainTrend1Stop_ReOpen.mq5`, `TradeAlgorithms.mqh`, `JBrainTrend1Stop.mq5`, `JMA.mq5`

> The Exp_JBrainTrend1Stop_ReOpen trading system is based on the JBrainTrend1Stop indicator color change with adding to trend-following positions.

## Description

The Exp\_JBrainTrend1Stop\_ReOpen trading system is based on the [JBrainTrend1Stop](/en/code/758) indicator color change with adding to trend-following positions. A trade signal forms at a bar closing if the indicator color changes. Its volume is then further increased if profit in points increases a threshold fixed in the EA inputs.

The data on addings are stored in a string comment to a position in the following format: *number of addings/last trade price/last trade volume*.

Place JMA.ex5 and JBrainTrend1Stop.ex5 compiled files to the <terminal\_data\_folder>\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of trades on the chart](https://c.mql5.com/18/279/zTesterGraph__1.png "Fig.1. Examples of trades on the chart")

Fig.1. Examples of trades on the chart

Testing results for 2015 at GBPUSD H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/279/rTesterGraphReport__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
