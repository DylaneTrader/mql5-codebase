# Exp_VortexIndicator_MMRec_Duplex

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-01-02T14:33Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23180
- **Fichiers** : `Exp_VortexIndicator_MMRec_Duplex.mq5`, `TradeAlgorithms.mqh`, `VortexIndicator.mq5`

> Two identical trading systems (for long and short deals) based on the VortexIndicator indicator signals that can be configured in different ways within a single EA with an ability to change the volume of a forthcoming trade depending on the results of the previous trades for this trading system

## Description

Two identical trading systems (for long and short deals) based on the [VortexIndicator](/en/code/1228 "SilverTrend - an indicator for MetaTrader 5") indicator signals that can be configured in different ways within a single EA with an ability to change the volume of a forthcoming trade depending on the results of the previous trades for this trading system. The Expert Advisor is a result of further development of the [Exp\_VortexIndicator\_Duplex](/en/code/22489) trading system, the aim of which was to enable changing of the volume of opened positions.

The following Expert Advisor input blocks have been added for that purpose:

```
input uint    L_TotalMMTriger=5;    //L number of the last Buy deals to calculate stop loss
input uint    L_LossMMTriger=3;     //L number of losing Buy deals to reduce MM
input double  L_SmallMM=0.01;       //L Share of a deposit in a deal in case of loss
input double  L_MM=0.1;             //L Share of a deposit in a deal during normal trading
input MarginMode L_MMMode=LOT;      //L lot setting mode
```

and

```
input uint    S_TotalMMTriger=5;    //S number of the last Sell deals to calculate stop loss
input uint    S_LossMMTriger=3;     //S number of losing Sell deals to reduce MM
input double  S_SmallMM=0.01;       //S Share of a deposit in a deal in case of loss
input double  S_MM=0.1;             //S Share of a deposit in a deal during normal trading
input MarginMode S_MMMode=LOT;      //S lot setting mode
```

In case of such inputs and when selecting from the last five trades, three of which are loss-making in a single direction, the EA opens the next trade in the same direction having the volume of 0.01 lot. If there are less than three loss-making trades out of the last five ones, the position volume is 0.1.

For the Expert Advisor to operate, you should place the compiled **VortexIndicator.ex5** indicator files to **<terminal\_data\_directory>\MQL5\Indicators**.

The EA default input parameters were used in tests below. Stop Loss and Take Profit were not used in testing.

![Fig.1. Examples of deals on the chart with symmetrical settings.](https://c.mql5.com/18/290/hTesterGraph__1.png "Fig.1. Examples of deals on the chart with symmetrical settings.")

Fig.1. Examples of deals on the chart with symmetrical settings.  

Testing results for 2017 at EURAUD H8:

![Fig.2. Testing results chart.](https://c.mql5.com/18/290/zTesterGraphReport__1.png "Fig.2. Testing results chart.")

Fig.2. Testing results chart.
