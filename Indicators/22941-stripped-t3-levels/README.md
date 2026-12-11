# Stripped T3 levels

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-10-26T14:47Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22941
- **Fichiers** : `Stripped_T3_levels.mq5`

> Stripped T3 levels (T3 levels that can display the 3 phases of T3 calculation)

## Description

**Theory:**

Tim Tillson (that invented T3 indicator) used generalized DEMA in the T3 calculation. It is less known that there are 3 "levels" of that T3 calculation : GDEMA (as the first "level"), GDEMA of GDEMA (as the second "level") and GDEMA of GDEMA of GDEMA (which is the T3).

**This indicator:**

In it you can chose which "level" of the 3 you wish to be displayed. It is a sort of 3-in-1 indicator (since it is displaying the above described "levels"). It is also using self adjusting levels in order to identify trends. Instead of using slope of the calculated value, crosses of levels are used as trend direction, and that way they are filtering out the less significant slope changes that could lead to false signals.

**Usage:**

You can use the color changes of the values as signals.

![](https://c.mql5.com/18/289/cb__155.png)

PS: the "big picture" example where all 3 "levels" are displayed (just the type is different, the rest of the parameters is the same).

[![](https://c.mql5.com/18/289/cb__157.png)](https://c.mql5.com/18/289/cb__156.png "https://c.mql5.com/18/76/cb__53.png")
