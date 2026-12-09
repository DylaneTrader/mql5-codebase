# Adaptive moving average - double smoothed

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-02-23T15:29Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24775
- **Fichiers** : `AMA_0dst.mq5`

> Adaptive moving average - double smoothed

## Description

**Theory :**

> > In “Adaptive Moving Averages” in this issue, author Vitali Apirine introduces an adaptive moving average (AMA) technique based on Perry Kaufman’s KAMA (Kaufman adaptive moving average). His update to the original KAMA allows the new method to account for the location of the close relative to the high–low range. The author describes a trading system that combines the AMA and KAMA, suggesting that the combination may reduce the number of whipsaws relative to using either moving average by itself.
> >
> > This version is addressing one of the possible issues of AMA : being to nervous (changing the slope in some cases frequently). Double smoothing is eliminating some of those signals and making the AMA itself a bit "faster" too

**Usage :**

> You can use color changes as signals
>
> ![](https://c.mql5.com/18/292/cb__37.png)
>
> [![](https://c.mql5.com/18/292/example__75.png)](https://c.mql5.com/18/292/example__74.png "https://c.mql5.com/18/81/example__36.png")
