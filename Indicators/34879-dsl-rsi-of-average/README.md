# Dsl RSI of average

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2021-05-23T15:39Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/34879
- **Fichiers** : `Dsl_RSI_of_average.mq5`

> Discontinued signal line version RSI of averages

## Description

People have been using RSI for a long time, and there were quite a few attempts to make it less "nervous" (RSI really does tend to change direction - slope - very quickly, and that makes it hard to use in some occasions. One of the best known versions that was attempting to deal with that issue is the Rsi(oma) : RSI of moving average. It turned out that filtering prices prior to be used in rsi calculation is helping and that such an indicator is becoming a very useful too for trading

This version is doing all that Rsi of average does and is adding the discontinued signal lines to be used instead of some fixed levels as a criteria to enter or exit the trading position

![](https://c.mql5.com/18/294/Capture_cb__17.png)

[![](https://c.mql5.com/18/294/capture__35.png)](https://c.mql5.com/18/294/capture__34.png "https://c.mql5.com/18/97/capture__8.png")

**Recommendations:**

* Use it in any way you used the regular Rsi(oma)
* If you wish to have it similar to fixed levels version, use long dsl period (like period 1000 - it shall not slow down the terminal regardless of the length used - upper example at the bellow example)
* To have it similar to "simple slope mode" (but just similar, you can use very short period : like period 2 - lower example at the bellow example)

[![](https://c.mql5.com/18/294/Capture_y19__1.png)](https://c.mql5.com/18/294/Capture_x1w__1.png "https://c.mql5.com/18/97/Capture_x1w.PNG")
