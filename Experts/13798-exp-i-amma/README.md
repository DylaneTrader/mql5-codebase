# Exp_i-AMMA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-10-13T10:16Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13798
- **Fichiers** : `exp_i-amma.mq5`, `tradealgorithms.mqh`, `i-amma.mq5`

> The Exp_i-AMMA Expert Advisor is based on the reversal of the i-AMMA moving average direction.

## Description

The Exp\_i-AMMA Expert Advisor is based on the reversal of the i-AMMA moving average direction. The signal is formed when a bar is closing if there is change in the indicator direction.

This Expert Advisor requires the compiled indicator file i-AMMA.ex5 in order to run. Place it in <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Trade examples on the chart](https://c.mql5.com/18/273/0TesterGraph__1.png "Fig.1. Trade examples on the chart")

Fig.1. Trade examples on the chart

Testing results for 2014 on GBPUSD H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/273/hTesterGraphReport__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
