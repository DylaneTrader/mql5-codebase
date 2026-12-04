# Exp_Directed_Movement

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-06-30T12:57Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15575
- **Fichiers** : `Exp_Directed_Movement.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `Directed_Movement.mq5`

> Exp_Directed_Movement Expert Advisor is based on the change of color of the Directed_Movement indicator.

## Description

Exp\_Directed\_Movement Expert Advisor is based on the change of color of the [Directed\_Movement](/en/code/15560) indicator. The signal is formed when a bar is closing if there is change in cloud color of the indicator.

The Expert Advisor uses the compiled indicator file Directed\_Movement.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of trades on the chart](https://c.mql5.com/18/276/hTesterGraph__1.png "Fig.1. Examples of trades on the chart")

Fig.1. Examples of trades on the chart
