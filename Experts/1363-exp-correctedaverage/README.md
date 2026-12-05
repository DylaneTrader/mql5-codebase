# Exp_CorrectedAverage

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-28T08:51Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1363
- **Fichiers** : `exp_correctedaverage.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `correctedaverage.mq5`

> The breakthrough system with the CorrectedAverage Moving Average.

## Description

The breakthrough system with the [CorrectedAverage](/en/code/1341) Moving Average.

A signal to perform a deal is formed at bar closing when there is breakthrough on price level separated from Moving Average in a distance determined by the input parameter of the Expert Advisor.

```
input int Level=300;//the breakthrough level in points  
```

Place CorrectedAverage.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/259/xTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

Testing results for 2011 at AUDUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/hTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
