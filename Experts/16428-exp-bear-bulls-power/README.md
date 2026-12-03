# Exp_Bear_Bulls_Power

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-18T09:34Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16428
- **Fichiers** : `Exp_Bear_Bulls_Power.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `Bear_Bulls_Power.mq5`

> The Exp_Bear_Bulls_Power Expert Advisor is based on the Bear_Bulls_Power indicator color change.

## Description

The Exp\_Bear\_Bulls\_Power Expert Advisor is based on the [Bear\_Bulls\_Power](/en/code/16389) indicator color change. The signal is formed when a bar is closing if there is change in color of the indicator histogram.

This Expert Advisor requires the compiled indicator file Bear\_Bulls\_Power.ex5 in order to run. Place it to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig1. Examples of deals on the chart](https://c.mql5.com/18/278/1TesterGraph__1.png "Fig1. Examples of deals on the chart")

Fig1. Examples of deals on the chart

Testing results for 2015 at EURUSD H4:

![Fig.2. Chart of testing results](https://c.mql5.com/18/278/1TesterGraphReport__1.png "Fig.2. Chart of testing results")

Fig.2. Chart of testing results
