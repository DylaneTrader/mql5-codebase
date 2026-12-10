# RMA

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-02-08T21:37Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24541
- **Fichiers** : `RMA.mq5`

> RMA average

## Description

**Theory :**

> Found the formula on another forum that calls this type of calculation "rma". Frankly I do not know what does the "rma" come from, but decided to experiment a bit. Now the original formula is :

> > > rma = sma(price,period\*3) + sma (price,period\*2) - sma(price,period)

> The results are logical except for one thing : that formula tends to add too much lag. So, with just a little change - when the formula is changed to this :

> > > rma = sma(price,period\*3) - sma (price,period\*2) + sma(price,period)

> we get a much better fit and, as a sort of a surprise, average that is faster than any of the 4 basic averages using same period. So, this is our own metatrader rma indicator

**Usage :**

You can use it as any other average

![](https://c.mql5.com/18/291/cb__247.png)

[![](https://c.mql5.com/18/291/example__219.png)](https://c.mql5.com/18/291/example__218.png "https://c.mql5.com/18/80/example__64.png")
