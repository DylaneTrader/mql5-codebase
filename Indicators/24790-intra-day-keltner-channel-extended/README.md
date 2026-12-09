# Intra-day Keltner channel extended

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-02-24T14:56Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24790
- **Fichiers** : `Intraday_Keltner_channel_aextendeds.mq5`

> Intra-day Keltner channel extended

## Description

**Theory :**

> Keltner channel is calculated as SMA (Simple Moving Average) + ATR(Average True Range)\*multiplier. This version is using the intra-day ATR instead (published, with additional explanation here : [Intra-day ATR](/en/code/24788)). This version is also extending the "basic" version of the intra-day Keltner channel (from here : [Intra-day Keltner Channel](/en/code/24789) ) by applying the same resseting procedure to SMA (Simple Moving Average) calculation too. That means that the first SMA of the day is simply the price, second SMA of the day is SMA (2), and so on, till the desired period specified in the parameters is (if ever) reached)

**Usage :**

It can be used the same way as "regular" Keltner channel

![](https://c.mql5.com/18/292/cb__43.png)

[![](https://c.mql5.com/18/292/example__88.png)](https://c.mql5.com/18/292/example__87.png "https://c.mql5.com/18/81/example__42.png")
