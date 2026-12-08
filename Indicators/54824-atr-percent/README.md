# ATR Percent

- **Catégorie** : Indicators
- **Auteur** : [Aleksandr Slavskii](https://www.mql5.com/en/users/s22aa)
- **Publié** : 2025-08-06T12:32Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/54824
- **Fichiers** : `ATR_Percent.mq5`

> ATR %, ATR percentage, ATR percentage, ATR percentage, ATR percentage

## Description

ATR% is an ATR volatility indicator expressed as a percentage. It measures the average true price range for a certain period, taking into account not only daily highs and lows, but also possible price gaps.

100% in this indicator is the maximum possible volatility of the asset. On the junior timeframes ATR% in most cases takes values up to 3%, on the senior timeframes the values can be higher.

To calculate ATR%, the formula is used: ATRP = ATR / close \* 100, where ATR is the average value of the largest price spread for a certain period, and close is the current price of the asset.

[![](https://c.mql5.com/18/158/m44l.png)](https://c.mql5.com/18/158/654l.png "https://c.mql5.com/18/158/654l.png")

SZY. ATR vs ATR Percent. The same yuzh, but in the left hand.
