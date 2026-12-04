# Exp_HullTrendOSMA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-10-13T10:13Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13793
- **Fichiers** : `exp_hulltrendosma.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `hulltrendosma.mq5`

> The Exp_HullTrendOSMA Expert Advisor is based on the reversal of the HullTrendOSMA histogram direction.

## Description

The Exp\_HullTrendOSMA Expert Advisor is based on the reversal of the [HullTrendOSMA](/en/code/12793) histogram direction. The signal is formed when a bar is closing if there is change in the indicator direction.

This Expert Advisor requires the compiled indicator file HullTrendOSMA.ex5 in order to run. Place it in <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Trade examples on the chart](https://c.mql5.com/18/273/tTesterGraph__3.png "Fig.1. Trade examples on the chart")

Fig.1. Trade examples on the chart

Testing results for 2014 at GBPJPY H12:

![Fig.2. Testing results chart](https://c.mql5.com/18/273/8TesterGraphReport__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
