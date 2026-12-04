# Exp_XD-RangeSwitch

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-05-13T10:06Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2274
- **Fichiers** : `exp_xd-rangeswitch.mq5`, `tradealgorithms.mqh`, `xd-rangeswitch.mq5`

> A trading system that uses the XD-RangeSwitch semaphore, signal indicator.

## Description

A trading system that uses the [XD-RangeSwitch](/en/code/688) semaphore, signal indicator.

Trade decisions are made when colored arrow appear, if their direction is the same as the direction of deals or opposite to it.

```
input Mode   Direct=FalshDirect;  // Trade direction
```

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [TradeAlgorithms](/en/code/1578).

The Expert Advisor requires the compiled file of the indicator XD-RangeSwitch.ex5. Place it to terminal\_data\_folder\MQL5\Indicators.

![Figure 1 The instances of history of deals on the chart.](https://c.mql5.com/18/261/kTesterGraph__2.png "Figure 1 The instances of history of deals on the chart.")

Figure 1 The instances of history of deals on the chart.

Testing results for 2013 at EURUSD H4:

![Figure 2. Chart of testing results](https://c.mql5.com/18/261/Exp_XD-RangeSwitch_Test_Results_MQL5__2.png "Figure 2. Chart of testing results")

Figure 2. Chart of testing results
