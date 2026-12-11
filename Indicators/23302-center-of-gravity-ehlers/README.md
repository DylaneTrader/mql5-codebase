# Center of Gravity (Ehlers)

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-19T19:10Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23302
- **Fichiers** : `Center_of_Gravity.mq5`

> Center of Gravity (as originally described by John Ehlers)

## Description

**Theory:**

As John Ehlers describes it:

> The CG is computed in much the same way as the Ehlers Filter. The position of the balance point is the summation of the product of position within the observation window times the price at that position divided by the summation of prices across the window. The mathematical expression for this calculation is:

![](https://c.mql5.com/18/290/example__15.png)

**This version:**

Calculates the Center of Gravity indicator exactly the way it is described (including the trigger line, that is used the same way as in the original description). The only deviation is that you can chose the price (while in the original description only median price is used).

**Usage:**

You can use color changes as signals. CoG can not be bound to some levels, hence trying to add some fixed levels to it would not lead to meaningful result.

![](https://c.mql5.com/18/290/cb__47.png)
