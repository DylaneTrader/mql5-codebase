# Exp_CaudateXPeriodCandle_Tm_Plus

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-07-09T13:49Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21118
- **Fichiers** : `Exp_CaudateXPeriodCandle_Tm_Plus.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `CaudateXPeriodCandle.mq5`

> A trading system based on the signals of indicator CaudateXPeriodCandle, enabling to maintain your positions within a fixed period of time.

## Description

A trading system based on the [CaudateXPeriodCandle](/en/code/21083 "CaudateXPeriodCandle - an indicator for MetaTrader 5") indicator signals with the possibility to set a fixed position holding time. The signal is formed when a bar is closing if there appears a caudate candlestick. Once position holding time exceeds a preset fixed limit, the position is immediately closed:

```
input bool   TimeTrade=true;      //Enabling position exit by time
input uint   nTime=240;           //Open position holding time in minutes
```

For the generated EA to operate correctly, the compiled **CaudateXPeriodCandle.ex5** indicator file must be in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Note that the **TradeAlgorithms.mqh** library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578 "TradeAlgorithms - Library for MetaTrader 5").

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/285/bTesterGraph__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2016 at GBPUSD H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/285/7TesterGraphReport__3.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
