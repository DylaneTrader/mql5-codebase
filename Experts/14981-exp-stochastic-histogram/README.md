# Exp_Stochastic_Histogram

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-04-14T08:02Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14981
- **Fichiers** : `exp_stochastic_histogram.mq5`, `tradealgorithms.mqh`, `stochastic_histogram.mq5`

> A trading system based on the signals of the Stochastic_Histogram indicator.

## Description

A trading system based on the signals of the [Stochastic\_Histogram](/en/code/14933) indicator. The signal is formed when a bar is closing. The Expert Advisor uses one of the two methods to determine the trend depending on the input value:

```
input TrendMode TMode=Cross;                      // Trend detection method
```

1. Upon the intersection of the signal and the main line of the indicator with the change of the signal cloud color;
2. When the color of the histogram changes from a neutral gray to pink or lime, i.e. when the RVI oscillator enters the overbought or oversold zone.

The Expert Advisor uses the compiled indicator file Stochastic\_Histogram.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with the brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **during position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/275/aTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2015 at EURUSD H8:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/275/sTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
