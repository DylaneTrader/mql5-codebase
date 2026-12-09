# Squeeze

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-02-20T10:13Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24731
- **Fichiers** : `Squeeze.mq5`

> Squeeze indicator

## Description

**Theory :**

> There are different ways how traders are trying to determine if the market is trending or consolidating. One of the methods used is to compare standard deviation to average true range.
>
> * when standard deviation value is greater than average true range, then the market is supposed to be trending
> * when standard deviation value is less than average true range, then the market is supposed to be consolidating (ranging)
>
> This indicator is doing that.
>
> When the value of it is zero, then the market is in a "squeeze" mode (consolidating). When the value is different from 0, then it compares median price to average close and if it is above the average, it displays it as a trend up, and if it is bellow the average it displays it as a trend down (median is used as a "safer" choice to avoid too much signals)

**Usage :**

> You can use color (or lack of color) as signals
>
> ![](https://c.mql5.com/18/292/cb__27.png)
>
> [![](https://c.mql5.com/18/292/example__55.png)](https://c.mql5.com/18/292/example__54.png "https://c.mql5.com/18/81/example__26.png")
