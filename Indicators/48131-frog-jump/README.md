# Frog Jump

- **Catégorie** : Indicators
- **Auteur** : [Rajesh Kumar Nait](https://www.mql5.com/en/users/rajeshnait)
- **Publié** : 2024-02-09T21:10Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/48131
- **Fichiers** : `Frog_Jump.mq5`

> Hides Alone Candlesticks

## Description

In an algorithm experiment, candlesticks were studied with a behavior of frog jump. It is considered a frog never jumps a single block of leaf in the pond but covers a distance from leaf 1 to leaf 3 or more.

This indicator hides alone candlesticks which are excluded in that experiment of frog hopping. if candle is bull and next candle is bear and its previous candle was also bear, it is considered an alone candlestick and its hidden on chart, vice versa for bear candle.

![](https://c.mql5.com/18/158/6144062758591.png)

Left :  Hidden Alone Candlestick, Right : Normal Chart

[![](https://c.mql5.com/18/158/6325392058742__1.png)](https://c.mql5.com/18/158/6325392058742.png "https://c.mql5.com/18/153/6325392058742.png")
