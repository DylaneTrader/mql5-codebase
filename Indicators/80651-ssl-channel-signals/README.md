# SSL Channel Signals

- **Catégorie** : Indicators
- **Auteur** : [Deian Ivanov](https://www.mql5.com/en/users/deianivanov)
- **Publié** : 2026-12-07T09:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80651
- **Fichiers** : `SSL_Channel.mq5`

> SSL channel: SMA of highs/lows that swap on trend change, with arrows.

## Description

![SSL Channel Signals on XAUUSD M15](https://c.mql5.com/18/563/SSL_Channel.png "SSL Channel Signals on XAUUSD M15")

SSL Channel uses two simple moving averages, one of highs and one of lows. When price closes above the high average the channel turns bullish, and when it closes below the low average it turns bearish. The green and red lines cross at every trend change, and that cross is marked with an arrow.

Inputs: Period, alerts, push.

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.
