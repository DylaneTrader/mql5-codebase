# Exp_ColorXADX

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-01-14T11:59Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1384
- **Fichiers** : `exp_colorxadx.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `colorxadx.mq5`

> The trading system based on change of the trend direction and force of the trend displayed by the ColorXADX indicator.

## Description

The Exp\_ColorXADX trading system is based on changes of the trend direction displayed by the [ColorXADX](/en/code/586) indicator. A signal to perform a deal is formed at bar closing depending on the change of cloud color of the "XDi" indicator.

To eliminate triggering of the Expert Advisor on the flat the ability to determine the trend force is added into it which level determines whether there is enough trend force to open position. Deals filtering performs by the input parameter of this indicator:

```
input int ExtraHighLevel=30; //trend level enough to open the deal 
```

The deals filtering carried out only by the entry, exits are without filtering.

Place ColorXADX.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/259/mTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

 Testing results for 2011 at USDCHF H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/qTesterGraphReport__2.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
