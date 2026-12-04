# Exp_CCI_Woodies

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-06-30T12:58Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15581
- **Fichiers** : `Exp_CCI_Woodies.mq5`, `TradeAlgorithms.mqh`, `CCI_Woodies.mq5`

> Exp_Directed_Movement Expert Advisor is based on the change of color of the CCI_Woodies indicator.

## Description

Exp\_Directed\_Movement Expert Advisor is based on the change of color of the [CCI\_Woodies](/en/code/15579) indicator. The signal is formed when a bar is closing if there is change in cloud color of the indicator. The EA features the ability to trade against a trend:

```
input bool       Invert=false;          //Trade against a trend
```

The Expert Advisor uses the compiled indicator file CCI\_Woodies.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of trades on the chart](https://c.mql5.com/18/276/4TesterGraph__7.png "Fig.1. Examples of trades on the chart")

Fig.1. Examples of trades on the chart

Testing results for 2014 at EURUSD H6:

![Fig.2. Charts of testing results](https://c.mql5.com/18/276/mTesterGraphReport__1.png "Fig.2. Charts of testing results")

Fig.2. Charts of testing results
