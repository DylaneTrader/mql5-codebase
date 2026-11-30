# Heikin Ashi Engulfing

- **Catégorie** : Experts
- **Auteur** : [traderonemax](https://www.mql5.com/en/users/traderonemax)
- **Publié** : 2021-07-14T01:38Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/35628
- **Fichiers** : `heiken_ashi_engulf_ea_buy_mt5.mq5`, `heiken_ashi_engulf_sell_ea_mt5.mq5`

> & moving average , two rsi filters.

## Description

opens trades when a engulfing bar occurs at the SAME time as a change in heiken ashi colour

opening above moving averages, two rsi filters, set at 5 &14 periods.

* engulfing bar must close above the high of previous bear candle, (for bullish trades)
* explaned in terms of a buy trade
* inp15 maperiod, open of heikin ashi must be above 20 ema
* inp26 20 ema is above 30 ema
* inp27 rsi period
* candle shift, start bar in which levels are measured ,candles period endbar, between these levels, set at 0-100 currently doing nothing
* may specify oversold and overbought lvls
* exception bars are not within these lvls.
* inp28 same as inp 27, for a second rsi filter
* variable moving average type
* mobile and native platform alerts.

![f](https://c.mql5.com/18/295/Screenshot_1__5.png "f")

[![g](https://c.mql5.com/18/295/Screenshot_242__5.png "g")](https://c.mql5.com/18/295/Screenshot_242__4.png "https://c.mql5.com/18/99/Screenshot_242.png")

[![g](https://c.mql5.com/18/295/Screenshot_242__7.png "g")](https://c.mql5.com/18/295/Screenshot_242__6.png "https://c.mql5.com/18/99/Screenshot_242__2.png")
