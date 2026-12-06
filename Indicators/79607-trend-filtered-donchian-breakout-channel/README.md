# Trend Filtered Donchian Breakout Channel

- **Catégorie** : Indicators
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-11-16T01:55Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79607
- **Fichiers** : `FXEA_Crypto_Trend_Channel.mq5`

> Plots a Donchian channel and a long-period SMA and marks only those closed-bar channel breakouts that are on the same side of the SMA.

## Description

The indicator plots a Donchian channel together with a long-period simple moving average and marks channel breakouts that agree with the moving average. The channel on each bar is the highest high and the lowest low of EntryChannel bars that end two bars back, so the bar that is tested for a breakout is not part of its own channel.

An upward breakout is marked when the previous bar closed above the upper channel line and above the SMA. A downward breakout is marked when the previous bar closed below the lower channel line and below the SMA. Breakouts against the SMA are ignored. With LongOnly enabled, only upward breakouts are marked.

The arrow is drawn on the bar that follows the breakout bar, 0.1 percent below its low for an upward breakout and 0.1 percent above its high for a downward one. The same arrow symbol is used for both directions, so the direction is read from its position relative to the bar. The conditions use closed bars only. The indicator works on any symbol and timeframe and needs at least EntryChannel + TrendSMA + 2 bars of history.

**Input parameters**

* **EntryChannel** - Donchian channel length in bars (default 20).
* **TrendSMA** - period of the trend filter SMA (default 200).
* **LongOnly** - mark upward breakouts only (default false).

Buffers: 0 - upper channel, 1 - lower channel, 2 - trend SMA, 3 - breakout arrows (0 where there is no arrow). The indicator does not place or manage trades.

![](https://c.mql5.com/18/561/crypto_trend_channel.png)

Donchian channel, trend SMA and filtered breakout arrows on BTCUSD H1
