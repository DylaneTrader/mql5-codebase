# Exp_Q2MA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-06-30T13:00Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15618
- **Fichiers** : `Exp_Q2MA.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `Q2MA.mq5`

> Exp_Q2MA is based on the change of color of the Q2MA indicator.

## Description

Exp\_Q2MA is based on the change of color of the [Q2MA](/en/code/15605) indicator. The signal is formed when a bar is closing if there is change in cloud color of the indicator. The EA features the ability to trade against a trend:

```
input bool       Invert=false;          //Trade against a trend
```

The Expert Advisor uses the compiled indicator file Q2MA.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of trades on the chart](https://c.mql5.com/18/276/tTesterGraph__1.png "Fig.1. Examples of trades on the chart")

Fig.1. Examples of trades on the chart

Testing results for 2014 at GBPUSD H4:

![Fig.2. Charts of testing results](https://c.mql5.com/18/276/5TesterGraphReport__3.png "Fig.2. Charts of testing results")

Fig.2. Charts of testing results
