# Exp_ColorJFatl_Digit_Duplex

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-01-22T09:33Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19344
- **Fichiers** : `Exp_ColorJFatl_Digit_Duplex.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `ColorJFatl_Digit.mq5`

> Two identical trading systems based on the change in the ColorJFatl_Digit moving direction for long and short trades, which can be configured in different ways in one Expert Advisor.

## Description

Two identical trading systems based on the change in the [ColorJFatl\_Digit](/en/code/15735 "ColorJFatl_Digit - indicator for MetaTrader 5") moving direction for long and short trades, which can be configured in different ways in one Expert Advisor. For this purpose, all input parameters can be divided into two large groups:

1. Parameters starting with the letter L are used for managing long positions
2. Parameters starting with the letter S are used for managing short positions

```
//+----------------------------------------------+
//| EA's input parameters for long positions     |
//+----------------------------------------------+
input uint    L_Magic=777;          //L magic number
input double  L_MM=0.1;             //L share of a deposit per trade
input MarginMode L_MMMode=LOT;      //L lot setting mode
```

```
//+----------------------------------------------+
//| EA's input parameters for short positions    |
//+----------------------------------------------+
input uint    S_Magic=555;          //S magic number
input double  S_MM=0.1;             //S share of a deposit per trade
input MarginMode S_MMMode=LOT;      //S lot setting mode
```

Different magic numbers are used for these trading systems, so they are two independent systems. Real financial markets are rarely symmetric. Different parameters of the same trading systems are often needed for trading in the rising and falling market. To properly configure the EA, you should first test only one trading system and disable the second one.

```
input bool    L_PosOpen=true;       //L permission to enter long positions
input bool    L_PosClose=true;      //L permission to exit long positions
```

After that perform the same for the second system.

For a correct operation of the Expert Advisor, you should add the ColorJFatl\_Digit.ex5 compiled indicator file to <terminal\_data\_folder>\MQL5\Indicators.

Default input parameters of the Expert Advisor were used during the tests shown below. Stop Loss and Take Profit were not used during testing.

![Fig.1. Examples of deals on the chart with symmetrical settings](https://c.mql5.com/18/282/yTesterGraph__1.png "Fig.1. Examples of deals on the chart with symmetrical settings")

Fig.1. Examples of deals on the chart with symmetrical settings.

Testing results for 2015 at EURAUD H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/282/mTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart.

![Fig.2. Examples of deals on the chart with non-symmetrical settings](https://c.mql5.com/18/282/dTesterGraph_1__1.png "Fig.2. Examples of deals on the chart with non-symmetrical settings")

Fig.2. Examples of deals on the chart with non-symmetrical settings.
