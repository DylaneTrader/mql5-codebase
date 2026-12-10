# MACD slope divergence - multi time frame version

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-02-03T19:41Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24468
- **Fichiers** : `MACD_slope_divergence_tmtfw.mq5`

> Short description.

## Description

**Theory :**

The original was posted here : [MACD Slope Divergence](/en/code/23340). This version is extended in a couple of things :

> * possible channels background color is added. to avoid drawing channel back color, simply set the color to none (see second example)
> * multi time frame support added. apart from the standard time frames supported by the metatrader 5, you have 3 "special" time frames :
>
> + next higher time frame (first time frame higher than the current  chart time frame)
> + second higher time frame (second time frame higher than the current  chart time frame)
> + third higher time frame (third time frame higher than the current  chart time frame)

**Usage :**

It can be used for divergences detection

![](https://c.mql5.com/18/291/cb__223.png)

[![](https://c.mql5.com/18/291/example__171.png)](https://c.mql5.com/18/291/example__170.png "https://c.mql5.com/18/80/example__40.png")
