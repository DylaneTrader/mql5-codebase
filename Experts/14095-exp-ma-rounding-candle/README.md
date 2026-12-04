# Exp_MA_Rounding_Candle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-11-04T07:40Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14095
- **Fichiers** : `exp_ma_rounding_candle.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `ma_rounding.mq5`, `ma_rounding_candle.mq5`

> The Exp_MA_Rounding_Candle Expert Advisor is based on the MA_Rounding_Candle indicator candlestick color change.

## Description

The Exp\_MA\_Rounding\_Candle Expert Advisor is based on the [MA\_Rounding\_Candle](/en/code/14082) indicator candlestick color change. The signal is formed when a bar is closing if there is change in candlestick color.

Place MA\_Rounding\_Candle.ex5 and MA\_Rounding.ex5 compiled files to the <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of deals on the chart](https://c.mql5.com/18/274/iTesterGraph__2.png "Fig.1. Examples of deals on the chart")

Fig.1. Examples of deals on the chart

Testing results for 2014 at USDJPY H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/274/gTesterGraphReport_en__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
