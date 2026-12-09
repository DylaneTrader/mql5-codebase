# SmoothStep (generalized)

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2022-04-24T19:45Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39119
- **Fichiers** : `SmoothStep_dgeneralizedi.mq5`

> SmoothStep (generalized)

## Description

Generalized version of the smooth step indicator (originally posted here : [SmoothStep](/en/code/39118)).

This version is using a property of a smooth step that it can be further smoothed - based on **Kenneth H. Perlin's** (a professor in the Department of [Computer Science](https://en.wikipedia.org/wiki/Computer_Science "Computer Science") at [New York University](https://en.wikipedia.org/wiki/New_York_University "New York University")) idea

- when order 0 is used, it is the same as built in stochastic / 100 (with slowing in stochastic set to 1)
- when order 1 is used, it is the same as the smooth step indicator
- when any higher order is used, it filters further the signal while keeping the values in the expected ranges

![](https://c.mql5.com/18/295/Capture_cb__66.png)

[![](https://c.mql5.com/18/295/Capture__141.png)](https://c.mql5.com/18/295/Capture__140.png "https://c.mql5.com/18/104/Capture__2.png")

**Recommendations:**

* You can use it in similar ways stochastic
* You can use it in any code that needs to have normalized values as inputs
