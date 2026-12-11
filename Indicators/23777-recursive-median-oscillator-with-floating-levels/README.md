# Recursive Median Oscillator - with floating levels

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-12-21T09:11Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23777
- **Fichiers** : `RMO_jflv.mq5`

> Recursive Median Oscillator - with floating levels

## Description

**Theory :**

> > In “Recursive Median Filters” in March 2018 issue of TASC, author John Ehlers presents an approach for filtering out extreme price and volume data that can throw off typical averaging calculations. Ehlers goes on to present a novel oscillator using this technique, comparing its response to the well-known RSI. He notes that by being able to smooth the data with the least amount of lag, the recursive median oscillator may give the trader a better view of the bigger picture.

**Usage :**

Ehlers suggests usage as signals on zero line cross. This version instead adds floating levels and, implicitly, makes it an adaptive indicator. To reflect the additions, now you have a choice when to change colors of the indicator :

* change when the slope of RMO changes
* change when the RMO crosses outer floating levels (default)
* change when the RMO crosses the middle (dynamic "zero") level

![](https://c.mql5.com/18/291/cb__57.png)

**PS:**

Indicator is using default parameters as specified in the original. But you might want to experiment with that and using longer high pass periods seems to produce interesting results (as in the example)

[![](https://c.mql5.com/18/291/example__29.png)](https://c.mql5.com/18/291/example__28.png "https://c.mql5.com/18/78/example__14.png")
