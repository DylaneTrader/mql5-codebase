# Exp_BlauErgodicMDI

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-01-27T14:38Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1987
- **Fichiers** : `exp_blauergodicmdi.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `blauergodicmdi.mq5`

> This trading system uses the BlauErgodicMDI oscillator.

## Description

This trading system uses the [BlauErgodicMDI](/en/code/1958) oscillator.

A trade decision is performed when the histogram changes direction, at the breakthrough of the zero line or when the color of the signal line cloud changes.

The following input parameter is used for selecting an entry algorithm option:

```
input AlgMode Mode=twist;   // Algorithm for entering the market
```

For a correct operation of the EA, place the compiled indicator file BlauErgodicMDI.ex5 to the terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. Other variants of this library can be downloaded from [https://www.mql5.com/en/code/1578](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/260/wTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2012-2013 (GBPUSD, H4):

![Fig. 2. Chart of testing results](https://c.mql5.com/18/260/5TesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
