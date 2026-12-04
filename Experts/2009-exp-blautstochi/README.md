# Exp_BlauTStochI

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-01-30T11:06Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2009
- **Fichiers** : `exp_blautstochi.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `blautstochi.mq5`

> Trading system using the BlauTStochI indicator.

## Description

Trading system using the [BlauTStochI](/en/code/1986) oscillator.

A trade decision is made when the histogram changes direction or at the breakthrough of the zero line. The following input parameter is used for selecting an entry algorithm option:

```
input AlgMode Mode=twist;    // Algorithm for entering the market
```

For a correct operation of the EA, place the compiled indicator file BBlauTstochI.ex5 to the terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. Other variants of this library can be downloaded from [https://www.mql5.com/en/code/1578](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/260/Exp_BlauTStochI_Trade_Signals_MQL5__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2012 at GBPJPY H4:

![Fig. 2. EA testing results for 2012](https://c.mql5.com/18/260/Exp_BlauTStochI_Test_Results_MQL5__1.png "Fig. 2. EA testing results for 2012")

Fig. 2. EA testing results for 2012
