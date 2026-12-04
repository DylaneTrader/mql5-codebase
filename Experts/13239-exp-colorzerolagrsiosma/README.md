# Exp_ColorZerolagRSIOSMA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-07-24T16:04Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13239
- **Fichiers** : `exp_colorzerolagrsiosma.mq5`, `tradealgorithms.mqh`, `colorzerolagrsiosma.mq5`

> The Exp_ColorZerolagRSIOSMA Expert Advisor is based on the ColorZerolagRSIOSMA histogram change of direction.

## Description

The Exp\_ColorZerolagRSIOSMA Expert Advisor is based on the [ColorZerolagRSIOSMA](/en/code/13237) histogram change of direction. The signal is formed when a bar is closing if there is a change in the oscillator direction.

This Expert Advisor requires the compiled indicator file ColorZerolagRSIOSMA.ex5 in order to run. Place it in <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Trade examples on the chart](https://c.mql5.com/18/272/yTesterGraph__1.png "Fig.1. Trade examples on the chart")

Fig.1. Trade examples on the chart

Testing results for 2014 on GBPJPY H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/272/9TesterGraphReport__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
