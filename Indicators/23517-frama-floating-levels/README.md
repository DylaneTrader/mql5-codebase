# Frama - floating levels

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-12-05T16:41Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23517
- **Fichiers** : `Frama_9fll.mq5`

> Fractal Adaptive Moving Average with floating levels

## Description

**Theory :**

The original version of this indicator was posted with a detailed description here : [Frama](/en/code/23515) . In this version we are adding one feature that is probably needed in order to make the frama indicator easier to use : floating levels. That way we can determine the trend without an attempt to us the slope of the frama for that (which might cause a lot of false signals, especially if chosen price usage for fractal estimation method is used). Default method for color changing is the cross of outer levels which is recommended if you intend to use the indicator in "trending" mode

**Usage :**

You can use the color change as signals in this indicator

![](https://c.mql5.com/18/291/cb__9.png)
