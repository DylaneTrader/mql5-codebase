# Bollinger bands - squeeze

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-02-20T17:51Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24735
- **Fichiers** : `Bollinger_bands_usqueezex.mq5`

> Bollinger bands - squeeze

## Description

**Theory :**

> The "squeeze" method (indicator doing that was posted here : [Squeeze](/en/code/24731) )is usually (due to the nature of calculation - since it uses standard deviations as a part of calculation) associated with Bollinger bands indicator. This indicator is doing that : combining the Bollinger bands and the "squeeze" into one indicator

**Usage :**

> Check if the middle Bollinger bands value has a color or not. If it does not have a color (it is gay), according to theory the market is consolidating and you can expect a break in either direction. Use the Bollinger bands itself for estimation of the possible direction and then use the color change as signal. The color of the middle line is not based on middle line slope, but on the median price position related to that value
>
> The ATR and deviation bands multipliers used as default are the ones that are usually used for that. Some experimenting with those parameters is advised before you use the indicator for trading decisions

![](https://c.mql5.com/18/292/cb__31.png)

[![](https://c.mql5.com/18/292/example__63.png)](https://c.mql5.com/18/292/example__62.png "https://c.mql5.com/18/81/example__30.png")
