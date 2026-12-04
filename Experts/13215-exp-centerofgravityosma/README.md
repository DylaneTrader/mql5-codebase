# Exp_CenterOfGravityOSMA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-07-03T12:01Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13215
- **Fichiers** : `exp_centerofgravityosma.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `centerofgravityosma.mq5`

> The Exp_CenterOfGravityOSMA Expert Advisor is based on the CenterOfGravityOSMA histogram change of direction.

## Description

The Exp\_CenterOfGravityOSMA Expert Advisor is based on the [CenterOfGravityOSMA](/en/code/13154) histogram change of direction. The signal is formed when a bar is closing if there is change in Moving Average direction.

This Expert Advisor requires the compiled indicator file CenterOfGravityOSMA.ex5 in order to run. Place it in <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Trade examples on the chart](https://c.mql5.com/18/191/xTesterGraph__1.png "Fig.1. Trade examples on the chart")

Fig.1. Trade examples on the chart

Testing results for 2014 on USDJPY H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/191/nTesterGraphReport__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
