# Hann filter

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2021-11-18T19:47Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/37184
- **Fichiers** : `Hann_filter.mq5`

> Hann filter

## Description

This is a variation of a digital filter using Hann windowing for filtering

* with "speed up" factor set to 0, it is the same as original filter
* any speed up factor > 0 makes it a bit more responsive

![](https://c.mql5.com/18/295/Capture_cb__30.png)

The difference between the default (the green/red line) and the same period but with "speed up" factor set to 5

[![](https://c.mql5.com/18/295/Capture__61.png)](https://c.mql5.com/18/295/Capture__60.png "https://c.mql5.com/18/101/Capture__10.png")

**Recommendations:**

* Use it as any digital filter / average
* When using speed up factor, the greater the speed up factor the "faster" the filter will be but you might lose the smoothness. Some balance in this has to be found by experimenting with the speed up factor
