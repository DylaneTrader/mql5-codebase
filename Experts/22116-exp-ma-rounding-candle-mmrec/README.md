# Exp_MA_Rounding_Candle_MMRec

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-10-25T14:58Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22116
- **Fichiers** : `Exp_MA_Rounding_Candle_MMRec.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `MA_Rounding.mq5`, `MA_Rounding_Candle.mq5`

> The trading system based on the MA_Rounding_Candle indicator signals with an ability to change the volume of a forthcoming trade depending on the results of the previous trades for this trading system

## Description

The trading system based on the [MA\_Rounding\_Candle](/en/code/14082 "ColorXPWMA_Digit - indicator for MetaTrader 5") indicator signals with an ability to change the volume of a forthcoming trade depending on the results of the previous trades for this trading system. Trading signals are formed when a bar closes if a trend has changed (which is displayed by candles changing their color).

The block of input EA variables is added for managing volumes of opened positions:

```
input uint    BuyTotalMMTriger=5; // The number of the last Buy deals to calculate stop loss
input uint    BuyLossMMTriger=3;  // The number of losing Buy deals to reduce MM
input uint    SellTotalMMTriger=5;// The number of the last Sell deals to calculate stop loss
input uint    SellLossMMTriger=3; // The number of losing Sell deals to reduce MM
input double  SmallMM_=0.01;      // Share of a deposit in a deal in case of loss
input double  MM=0.1;             // Share of a deposit in a deal during normal trading
input MarginMode MMMode=LOT;      // Lot value determining method
```

In case of such inputs and when selecting from the last five trades, three of which are loss-making in a single direction, the EA opens the next trade in the same direction having the volume of 0.01 lot. If there are less than three loss-making trades out of the last five ones, the position volume is 0.1.

For the generated EA to operate correctly, the compiled files of indicators **MA\_Rounding.ex5** and **MA\_Rounding\_Candle.ex5** should be present in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Default Expert Advisor's input parameters with stops have been used during tests shown below.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/287/jTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

GBPJPY H1 testing results over the year of 2017:

![Fig. 2. Test results chart](https://c.mql5.com/18/287/8TesterGraphReport__1.png "Fig. 2. Test results chart")

Fig. 2. Test results chart
