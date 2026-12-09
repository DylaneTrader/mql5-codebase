# McGinley dynamic (official)

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2020-11-03T14:33Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/31753
- **Fichiers** : `McGinley_dynamic_average_rofficial1.mq5`

> McGinley dynamic (official version - as described by John R. McGinley)

## Description

**The cause to make this :**

> When almost all the descriptions of some indicator are something like this :
>
> The McGinley Dynamic indicator is a type of moving average that was designed to track the market better than existing moving average indicators. It is a technical indicator that improves upon moving average lines by adjusting for shifts in market speed....
>
> and so on ...
>
> then one starts to wonder what is in that indicator that makes it so "good". There is a significant confusion at how the available versions are calculated, and it seems, that as far as metatrader is concerned, the formula used is almost always the wrong formula. This version uses the original formula and one "improved" formula. 

> The original version is, without going into too much details, regardless of the bombshell descriptions, "slower" than usual averages (ie: lagging more than the averages it is usually compared to - like EMA or SMA). One might argue that it is done intentionally (to follow the "trend") but that we shall leave to others. The fact is that in the meantime one "improved" formula has appeared that obviously had an intention to make the indicator values closer to the compared ones, and it makes close to EMA. This version can calculate both the original formula and the "improved" version. The original formula is :
>
> ![](https://c.mql5.com/18/294/Capture__5.png)

![](https://c.mql5.com/18/294/Capture_cb__3.png)

> Comparison of the original formula to EMA and SMA (the gray lines)
>
> [![](https://c.mql5.com/18/294/Capture_q1c__1.png)](https://c.mql5.com/18/294/Capture_b1b__1.png "https://c.mql5.com/18/94/Capture_b1b.PNG")
>
> Comparison of the "improved" formula compared to those same EMA and SMA
>
> [![](https://c.mql5.com/18/294/Capture_n2u__1.png)](https://c.mql5.com/18/294/Capture_92s__1.png "https://c.mql5.com/18/94/Capture_92s.png")

**Usage :**

> Use it as any other average indicator applied to prices

**Important :**

> From the original formula it is obvious that the indicator has a fatal flaw : if there are 0 values in the series that it is applied to, then the indicator fails to produce meaningful result. If should be used only on data that never has 0 values
