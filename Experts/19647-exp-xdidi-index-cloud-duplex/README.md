# Exp_XDidi_Index_Cloud_Duplex

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-03-01T10:56Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19647
- **Fichiers** : `Exp_XDidi_Index_Cloud_Duplex.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `XDidi_Index_Cloud.mq5`

> Two identical trading systems based on the change in the color of the XDidi_Index_Cloud indicator cloud for long and short trades, which can be configured in different ways in one Expert Advisor.

## Description

Two identical trading systems based on the change in the color of the [XDidi\_Index\_Cloud](/en/code/14655 "XDidi_Index - indicator for MetaTrader 5") indicator cloud for long and short trades, which can be configured in different ways in one Expert Advisor. For this purpose, all input parameters can be divided into two large groups:

1. Parameters starting with the letter L are used for managing long positions
2. Parameters starting with the letter S are used for managing short positions

```
//+----------------------------------------------+
//| EA's input parameters for long positions     |
//+----------------------------------------------+
input uint    L_Magic=777;          //L magic number
input double  L_MM=0.1;             //L share of a deposit per trade
input MarginMode L_MMMode=LOT;      //L lot setting mode
//+----------------------------------------------+
//| EA's input parameters for short positions    |
//+----------------------------------------------+
input uint    S_Magic=555;          //S magic number
input double  S_MM=0.1;             //S share of a deposit per trade
input MarginMode S_MMMode=LOT;      //S lot setting mode
```

Different magic numbers are used for these trading systems, so they are two independent systems. Real financial markets are rarely symmetric. Different parameters of the same trading systems are often needed for trading in the rising and falling market. To properly configure the EA, you should first test only one trading system and disable the second one using special switchers.

```
input bool    L_PosOpen=true;       //L permission to enter long positions
input bool    L_PosClose=true;      //L permission to exit long positions
```

After that perform the same for the second system.

For a correct operation of the Expert Advisor, you should save the **XDidi\_Index\_Cloud.ex5** compiled indicator file to <terminal\_data\_folder>\MQL5\Indicators.

Default input parameters of the Expert Advisor were used during the tests shown below. Stop Loss and Take Profit were not used during testing.

![Fig.1. Examples of deals on the chart with symmetrical settings.](https://c.mql5.com/18/282/pTesterGraph__1.png "Fig.1. Examples of deals on the chart with symmetrical settings.")

Fig.1. Examples of deals on the chart with symmetrical settings.

Testing results for 2016 at USDJPY H6:

![Fig. 2. Testing results chart.](https://c.mql5.com/18/282/TesterGraphReport__1.png "Fig. 2. Testing results chart.")

Fig. 2. Testing results chart.

![Fig.2. Examples of deals on the chart with non-symmetrical settings.](https://c.mql5.com/18/282/9TesterGraph_1__1.png "Fig.2. Examples of deals on the chart with non-symmetrical settings.")

Fig.2. Examples of deals on the chart with non-symmetrical settings.
