# Exp_ForexProfitBoost_2nb

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-04-10T14:47Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/12711
- **Fichiers** : `exp_forexprofitboost_2nb.mq5`, `TradeAlgorithms.mqh`, `forexprofitboost_2nb.mq5`

> A trading system using the ForexProfitBoost_2nb indicator.

## Description

A trading system using the [ForexProfitBoost\_2nb](/en/code/12602) indicator.

A trade decision is made when the trend changes direction determined by bars changing their color from blue to pink and vice versa.

This Expert Advisor requires the compiled indicator file ForexProfitBoost\_2nb.ex5 in order to run. Place it in <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at [https://www.mql5.com/en/code/1578](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/271/tTesterGraph__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2014 at USDJPY H6:

![Fig. 2. Testing results chart](https://c.mql5.com/18/271/wTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
