# Exp_Modified_Optimum_Elliptic_Filter

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-04-10T15:07Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/12549
- **Fichiers** : `Exp_Modified_Optimum_Elliptic_Filter.mq5`, `TradeAlgorithms.mqh`, `Modified_Optimum_Elliptic_Filter.mq5`

> A trading system using the Modified_Optimum_Elliptic_Filter indicator.

## Description

A trading system using the [Modified\_Optimum\_Elliptic\_Filter](/en/code/597) indicator.

A trade decision is made when the average changes direction.

This Expert Advisor requires the compiled indicator file Modified\_Optimum\_Elliptic\_Filter.ex5 in order to run. Place it to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at link: [TradeAlgorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/271/Exp_Modified_Optimum_Elliptic_Filter_Expert_Advisor_MetaTrader5__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2014 at USDJPY H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/271/9TesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
