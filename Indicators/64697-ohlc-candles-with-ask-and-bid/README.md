# OHLC Candles with Ask and Bid

- **Catégorie** : Indicators
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2025-10-10T11:02Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/64697
- **Fichiers** : `OHLC_Candles_with_Ask_and_Bid.mq5`

> A candlestick chart which connects the ask price and bid price to the high and low of the candles

## Description

This is a candlestick chart which connects the high of the candle to the ask price if it is currently higher than the current high. The bid price is argued to always be the same as the close price, but it is also included in the logic either way so that the low of the candle connects to the bid price if it is ever lower.

The ask price is always higher than the bid so it makes sense to connect the candles to the ask and bid this way, and it leaves no prices and spreads hidden. The ask line can always be activated on the chart, but ask prices are more tangible if they are seen this way.

Normal OHLC chart:

[![Normal OHLC](https://c.mql5.com/18/169/normal__1.png "Normal OHLC")](https://c.mql5.com/18/169/normal.png "https://c.mql5.com/18/169/normal.png")

OHLC with ask and bid:

[![OHLC chart revealing ask price](https://c.mql5.com/18/169/ask_candle__1.png "OHLC chart revealing ask price")](https://c.mql5.com/18/169/ask_candle.png "https://c.mql5.com/18/169/ask_candle.png")
