# Filtered frama

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-12-05T17:20Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23519
- **Fichiers** : `Frama_nfilteredu.mq5`

> Fractal Adaptive Moving Average with value filter

## Description

**Theory :**

The original version of this indicator was posted with a detailed description here : [Frama](/en/code/23515) . In this version we are adding another feature that can be used in order to make the frama indicator easier to use : value filtering. That way we can determine the trend without an attempt to us the slope of the frama for that (which might cause a lot of false signals, especially if chosen price usage for fractal estimation method is used).

**Usage :**

You can use the color change as signals in this indicator. Some experimenting with the filter size and frama method calculations is advised

![](https://c.mql5.com/18/291/cb__11.png)
