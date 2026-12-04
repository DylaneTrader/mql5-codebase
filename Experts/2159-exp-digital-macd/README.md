# Exp_Digital_MACD

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-03-25T15:12Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2159
- **Fichiers** : `exp_digital_macd.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `digital_macd.mq5`

> Trading system using the Digital_MACD indicator.

## Description

Trading system using the [Digital\_MACD](/en/code/2114) indicator.

A trade signal is formed when a bar is closing if the MACD histogram breaks through the zero level or direction of the histogram or signal line has changed, and if the histogram breaks through the signal line.

The following input parameter is used for selecting an entry algorithm option:

```
input AlgMode Mode=MACDtwist;  // Algorithm for market entering
```

The Expert Advisor requires the compiled file of the indicator Digital\_MACD.ex5. Place it to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [TradeAlgorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1 The instances of history of deals on the chart.](https://c.mql5.com/18/260/lTesterGraph__3.png "Fig. 1 The instances of history of deals on the chart.")

Fig. 1 The instances of history of deals on the chart.

Testing results for 2013 at USDJPY H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/260/Exp_Digital_MACD_MQL5_Test_Results__1.png "Fig. 2. Chart of testing results")

Fig. 2 Testing results
