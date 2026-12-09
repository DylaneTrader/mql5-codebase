# CCI - double smoothed Wilder's EMA filtered with floating levels

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-02-13T22:12Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24630
- **Fichiers** : `CCI_bdouble_smoothed_Wilders_EMAljfly.mq5`

> CCI - double smoothed Wilder's EMA filtered with floating levels

## Description

**Theory :**

> This CCI (Commodities Channel Index) indicator deviates from "regular" CCI in two main points :
>
> * it is using standard deviations for calculations (instead of using mean absolute deviation)
> * it is allowing us to use double smoothed Wilder's EMA for price filtering (and that way it filters out some false signals)

> Also, in order to help finding out trends, floating levels are added to the indicator. You can use 3 coloring modes :
>
> * color change on outer levels cross
> * color change on middle level cross
> * color change on slope change

**Usage :**

You can use color changes as signals

![](https://c.mql5.com/18/291/cb__267.png)

[![](https://c.mql5.com/18/292/example__85.png)](https://c.mql5.com/18/291/example__258.png "https://c.mql5.com/18/80/example__84.png")
