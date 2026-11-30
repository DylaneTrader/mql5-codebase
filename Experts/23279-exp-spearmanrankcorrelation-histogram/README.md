# Exp_SpearmanRankCorrelation_Histogram

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-01-02T14:40Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23279
- **Fichiers** : `Exp_SpearmanRankCorrelation_Histogram.mq5`, `TradeAlgorithms.mqh`, `SpearmanRankCorrelation_Histogram.mq5`

> The trading system based on SpearmanRankCorrelation_Histogram indicator signals

## Description

A trading system based on the signals of the [SpearmanRankCorrelation\_Histogram](/en/code/1522) indicator. The signal is formed at the bar Close. There are three possible position entry and exit algorithms.

1. Entry and exit at a zero breakout;
2. Entry in overbought and oversold zones, exits at zero breakout;
3. Entry and exit only in the overbought and oversold zones.

To set one of these options, change the value of the following input parameter:

```
input TradeMode Trade_Mode=ENUM_TRADE_MODE_1;    //Entry and exit algorithm
```

For the generated EA to operate correctly, the compiled **SpearmanRankCorrelation\_Histogram.ex5** indicator file should be available in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **during position opening**.

The EA default input parameters were used in tests below. Stop Loss and Take Profit were not used in testing.

![Fig. 1. Example of trades on the chart](https://c.mql5.com/18/194/gTesterGraph__1.png "Fig. 1. Example of trades on the chart")

Fig. 1. Example of trades on the chart

Testing results for 2017 on EURJPY H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/194/zTesterGraphReport__2.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
