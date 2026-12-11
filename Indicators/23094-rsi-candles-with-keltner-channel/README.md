# RSI candles with Keltner channel

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-06T19:16Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23094
- **Fichiers** : `Rsi_candles_with_Keltner_channel.mq5`

> RSI candles with Keltner channels

## Description

**Theory:**

This indicator is constructing RSI candles from RSI of open, high, low and close. Those same values are then used to calculate the ATR (Average True Range) of such RSI values (instead of using high, low and close, the indicator is using RSI high, RSI low and RSI close for "ATR" calculation) and then that value is used to display a Keltner channel of such RSI candles (average price used for Keltner middle value is the average of RSI high, low, open and close).

**Usage:**

You can use the breaks of the "Keltner channel" as an indicator of short term volatility / momentum estimate (since RSI itself is from the family of momentum indicators).

![](https://c.mql5.com/18/290/cb__1.png)
