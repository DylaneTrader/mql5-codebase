# Exp_BrainTrend2_AbsolutelyNoLagLwma_X2MACandle_MMRec

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-10-25T18:04Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22392
- **Fichiers** : `Exp_BrainTrend2_AbsolutelyNoLagLwma_X2MACandle_MMRec.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `AbsolutelyNoLagLwma.mq5`, `BrainTrend2_V2.mq5`, `X2MACandle.mq5`

> Three independent trading systems using BrainTrend_V2, AbsolutelyNoLagLWMA and X2MACandle indicators within a single EA with an ability to change the volume of a forthcoming trade depending on the results of the previous trades for this trading system

## Description

Three independent trading systems using [BrainTrend\_V2](/en/code/20838 "BrainTrend2_V2 - indicator for MetaTrader 5"), [AbsolutelyNoLagLWMA](/en/code/20775 "AbsolutelyNoLagLWMA - indicator for MetaTrader 5") and [X2MACandle](/en/code/22272) indicators within a single EA with an ability to change the volume of a forthcoming trade depending on the results of the previous trades for this trading system. Trading signals are formed when a bar closes if a trend has changed (which is displayed by any of the three indicators changing its color). The EA is a further complication of the [Exp\_BrainTrend2\_AbsolutelyNoLagLwma](/en/code/21210) and [Exp\_BrainTrend2\_AbsolutelyNoLagLwma\_MMRec](/en/code/21363) code by adding another trading system using the X2MACandle indicator.

The EA inputs are divided into three groups A, B and C according to indicators applied in trading systems:

* A - BrainTrend2\_V2;
* B - AbsolutelyNoLagLwma;
* C - X2MACandle.

Each trading system should be configured separately by disabling the remaining trading systems with the corresponding EA inputs:

```
input bool    A_BuyPosOpen=true;    //A Permission to enter long positions
input bool    A_SellPosOpen=true;   //A Permission to enter short positions
```

For the generated EA to operate correctly, the compiled files of indicators **BrainTrend2\_V2.ex5**, **AbsolutelyNoLagLwma.ex5** and **X2MACandle.ex5** should be present in the **<terminal\_data\_directory>\MQL5\Indicators**.

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/288/xTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2017 on EURJPY H6:

![Fig. 2. Test results chart](https://c.mql5.com/18/288/oTesterGraphReport__1.png "Fig. 2. Test results chart")

Fig. 2. Test results chart
