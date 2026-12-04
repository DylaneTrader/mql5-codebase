# Exp_DigVariation

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-08-17T12:32Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13554
- **Fichiers** : `exp_digvariation.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `digvariation.mq5`

> The Exp_DigVariation Expert Advisor is based on the reversal of the DigVariation non-normalized oscillator direction.

## Description

The Exp\_DigVariation Expert Advisor is based on the reversal of the [DigVariation](/en/code/1122) non-normalized oscillator direction. The signal is formed when a bar is closing if there is a change in the DigVariation oscillator direction.

This Expert Advisor requires the compiled indicator file DigVariation.ex5 in order to run. Place it in <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Trade examples on the chart](https://c.mql5.com/18/273/yTesterGraph__1.png "Fig.1. Trade examples on the chart")

Fig.1. Trade examples on the chart

Testing results for 2014 at GBPJPY H8:

![Fig.2. Testing results chart](https://c.mql5.com/18/273/qTesterGraphReport__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
