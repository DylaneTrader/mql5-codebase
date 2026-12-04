# Exp_BlauCSI

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-01-16T11:16Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1954
- **Fichiers** : `exp_blaucsi.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `blaucsi.mq5`

> Trading system using the BlauCSI indicator.

## Description

Trading system using the [BlauCSI](/en/code/1928) oscillator.

A trade decision is made when the histogram changes direction or at the breakthrough of the zero line. The following input parameter is used for selecting an entry algorithm option:

```
input AlgMode Mode=twist;         //the algorithm to enter the market
```

For a correct operation of the EA, place the compiled indicator file BBlauCSI.ex5 to the terminal\_data\_folder\MQL5\Indicators.

It should be considered that the TradeAlgorithms.mqh library file is designed to use Expert Advisors by brokers who offer **nonzero spread** and ability to set Stop Loss and Take Profit **simultaneously opening** a position. Other variants of this library can be downloaded from [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/260/lTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart

Testing results for 2012 on GBPUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/260/Blau_CSI_Trade_System_Test_Results_MQL5__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
