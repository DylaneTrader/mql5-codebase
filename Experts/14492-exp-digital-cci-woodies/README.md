# Exp_Digital_CCI_Woodies

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-01-20T10:54Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14492
- **Fichiers** : `exp_digital_cci_woodies.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `digital_cci_woodies.mq5`

> Trading system using the Digital_CCI_Woodies indicator.

## Description

Trading system using the [Digital\_CCI\_Woodies](/en/code/14490) indicator. The signal is formed when a bar is closing if there is change in cloud color.

The Expert Advisor requires the compiled indicator file Digital\_CCI\_Woodies.ex5 . Place it to terminal\_data\_directory\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Trade examples on the chart](https://c.mql5.com/18/275/cTesterGraph__3.png "Fig. 1. Trade examples on the chart")

Fig. 1. Trade examples on the chart

Testing results for 2014 at GBPJPY H6:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/275/yTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
