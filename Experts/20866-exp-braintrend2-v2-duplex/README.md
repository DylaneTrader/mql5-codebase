# Exp_BrainTrend2_V2_Duplex

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-06-18T15:11Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20866
- **Fichiers** : `Exp_BrainTrend2_V2_Duplex.mq5`, `TradeAlgorithms.mqh`, `BrainTrend2_V2.mq5`

> Two identical trading systems based on the signals of BrainTrend2_V2, for long and short trades, which can be configured in different ways within one Expert Advisor.

## Description

Two identical trading systems based on the signals of [BrainTrend2\_V2](/ru/code/20838 "BrainTrend2_V2 - an indicator for MetaTrader 5"), which can be configured in different ways within one Expert Advisor. For this purpose, all input parameters can be divided into two large groups:

1. Those having names starting with L are input parameters to manage long positions
2. Those starting with S are input parameters to manage short positions.

```
//+----------------------------------------------+
//| Input parameters of the EA for long trades   |
//+----------------------------------------------+
magic numberinput uint    L_Magic=777;          //L magic number
input double  L_MM=0.1;             //L share of a deposit per trade
input MarginMode L_MMMode=LOT;      //L lot setting mode
//+----------------------------------------------+
//| Input parameters of the EA for short trades  |
//+----------------------------------------------+
input uint    S_Magic=555;          //S magic number
input double  S_MM=0.1;             //S share of a deposit per trade
input MarginMode S_MMMode=LOT;      //S lot setting mode
```

Different magic numbers are used for these two trading systems, so they are two independent systems. Real financial markets are rarely symmetric. Absolutely different parameters of the same trading system are often needed for trading in the rising and falling market. To properly configure the EA, you should first test only one trading system, having disabled the second one using relevant switches.

```
input bool    L_PosOpen=true;       //L permission to enter long positions
input bool    L_PosClose=true;      //L permission to exit long positions
```

Upon that, perform the same for the second system.

For a correct operation of the Expert Advisor, you should save the **BrainTrend2\_V2.ex5** compiled indicator file to <terminal\_data\_folder>\MQL5\Indicators.

The EA default input parameters were used in tests below. Stop Loss and Take Profit were not used in testing.

![Fig.1. Examples of deals on the chart with symmetrical settings.](https://c.mql5.com/18/284/3TesterGraph__1.png "Fig.1. Examples of deals on the chart with symmetrical settings.")

Fig.1. Examples of deals on the chart with symmetrical settings.

Test results for GBPJPY H6 over the year 2016:

![Fig.2. Testing results chart.](https://c.mql5.com/18/284/1TesterGraphReport__1.png "Fig.2. Testing results chart.")

Fig.2. Testing results chart.

![Fig.3. Examples of deals on the chart with non-symmetrical settings.](https://c.mql5.com/18/284/iTesterGraph2__1.png "Fig.3. Examples of deals on the chart with non-symmetrical settings.")

Fig.3. Examples of deals on the chart with non-symmetrical settings.
