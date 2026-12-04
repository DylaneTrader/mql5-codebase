# Exp_BnB

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-08-06T15:28Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/11407
- **Fichiers** : `Exp_BnB.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `BnB.mq5`

> The Exp_BnB Expert Advisor is based on the signals of the trend indicator BnB.

## Description

The Exp\_BnB Expert Advisor is based on the signals of the trend indicator [BnB](/ru/code/11379).

The signal is formed when a bar is closing if there is change in cloud color of the indicator.

For a correct operation of the EA, place the compiled indicator file BnB.ex5 to terminal\_data\_older\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1 The instances of history of deals on the chart.](https://c.mql5.com/18/270/0TesterGraph__1.png "Fig. 1 The instances of history of deals on the chart.")

Fig. 1 The instances of history of deals on the chart.

Testing results for 2013 at XAUUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/270/oTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
