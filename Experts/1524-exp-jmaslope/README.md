# Exp_JMASlope

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-02-18T13:28Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1524
- **Fichiers** : `exp_jmaslope.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `jmaslope.mq5`

> The trading system is drawn on the basis of the signals of the JMASlope indicator.

## Description

This trading system is drawn on the basis of the JMASlope indicator. A signal to perform a deal is formed at bar closing.

Depending on input parameter value there is a choice of one of two algorithms of trading system:

```
input AlgMode Mode=breakdown; //an algorithm to enter the market
```

In the first algorithm the signal to perform a deal is formed if there was a breakthrough of the zero line. In the second algorithm the signal is formed when the oscillator changes its direction.

Place JMASlope.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals in the chart.](https://c.mql5.com/18/259/iTesterGraph__1.png "Fig. 1. The instances of history of deals in the chart.")

Fig. 1. The instances of history of deals in the chart.

Testing results for 2011 at XAUUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/6TesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
