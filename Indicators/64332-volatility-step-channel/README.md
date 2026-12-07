# Volatility Step Channel

- **Catégorie** : Indicators
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2025-10-01T15:52Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/64332
- **Fichiers** : `Volatility_Step_Channel.mq5`

> A channel which calculates local highs and local lows with volatility-adjusted lines

## Description

This is an experimental indicator I made which is similar to the donchian channel, but it is volatility-aware. The lines reflect extreme highs and lows offset by the ATR value at the index where the extreme high/low is found. This produces channel lines which are not touched by the candles, and this is essentially the good part about this, as the channel line can  be used as a tight stop loss price location which is not expected to get hit. In theory, the green line is a tight stop loss location for a buy, and the red line is a tight stop loss location for a sell. Please do not use this as a standalone tool for trading decisions, as it's based on qualitative price context which is always liable to change. The channel lines themselves will remain untouched by the candles.

[![Volatility Step Channel](https://c.mql5.com/18/169/Volatility_Step_Channel__1.PNG "Volatility Step Channel")](https://c.mql5.com/18/169/Volatility_Step_Channel.PNG "https://c.mql5.com/18/169/Volatility_Step_Channel.PNG")
