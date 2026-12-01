# Exp_XPeriodCandle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-07-09T13:50Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21119
- **Fichiers** : `Exp_XPeriodCandle.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `XPeriodCandle.mq5`

> A trading system based on the signals of indicator XPeriodCandle.

## Description

A trading system based on the signals of indicator [XPeriodCandle](/en/code/21082 "XPeriodCandle - an indicator for MetaTrader 5"). The signal to open a trade is formed when a bar is closing, if the trend direction changes, which is determined by the indicator candlesticks color.

For the generated EA to operate correctly, the compiled **XPeriodCandle.ex5** indicator file must be in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Note that the **TradeAlgorithms.mqh** library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578 "TradeAlgorithms - Library for MetaTrader 5").

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/285/pTesterGraph__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Test results for GBP H4 over the year 2016:

![Fig. 2. Testing results chart](https://c.mql5.com/18/285/2TesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
