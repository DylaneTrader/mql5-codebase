# Linear Regression Line (apply to)

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2024-06-26T16:05Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/50504
- **Fichiers** : `Linear_regression_line_fapply_toi.mq5`

> Linear regression line with an option to be applied to another indicators

## Description

Not all indicators are suitable to have an option to be applied to another indicator data via mt5 designed / allowed options. Linear regression line (original that uses "simple" prices posted here : [Linear Regression line](/en/code/50496)) is one that is suitable

We have regression channel as objects, but it needs to be constantly adjusted if we want it to follow new bars forming. Hence : here is the version that can be applied to another indicator(s)

![](https://c.mql5.com/18/298/Capture__11.png)

[![](https://c.mql5.com/18/298/Capture__13.png)](https://c.mql5.com/18/298/Capture__12.png "https://c.mql5.com/18/155/Capture__5.png")

PS: examples do not show it, but the color of lines changes depending on the slope of the regression line
