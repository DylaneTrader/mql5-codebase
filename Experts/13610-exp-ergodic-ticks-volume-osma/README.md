# Exp_Ergodic_Ticks_Volume_OSMA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-08-17T14:01Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13610
- **Fichiers** : `exp_ergodic_ticks_volume_osma.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `ergodic_ticks_volume_osma.mq5`

> The Exp_Ergodic_Ticks_Volume_OSMA Expert Advisor is based on the reversal of the Ergodic_Ticks_Volume_OSMA histogram direction.

## Description

The Exp\_Ergodic\_Ticks\_Volume\_OSMA Expert Advisor is based on the reversal of the Ergodic\_Ticks\_Volume\_OSMA histogram direction. The signal is formed when a bar is closing if there is a change in histogram direction.

This Expert Advisor requires the compiled indicator file Ergodic\_Ticks\_Volume\_OSMA.ex5 in order to run. Place it in <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Trade examples on the chart](https://c.mql5.com/18/273/mTesterGraph__1.png "Fig.1. Trade examples on the chart")

Fig.1. Trade examples on the chart

Testing results for 2014 on USDJPY H8:

![Fig.2. Testing results chart](https://c.mql5.com/18/273/pTesterGraphReport__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
