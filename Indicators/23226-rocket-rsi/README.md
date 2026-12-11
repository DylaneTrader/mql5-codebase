# Rocket RSI

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-14T19:19Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23226
- **Fichiers** : `Rocket_RSI.mq5`

> Rocket RSI

## Description

**Theory:**

In “RocketRSI—A Solid Propellant For Your Rocket Science Trading”, author John Ehlers introduces a new take on the classic RSI indicator originally developed by J. Welles Wilder. Ehlers begins by introducing a new version of the RSI based on a simple accumulation of up and down closes rather than averages. To this he applies a Fisher transform. He tells us that the resultant output is statistically significant spikes that indicate cyclic turning points with precision.

All in all, in the terms that we are used to, it is an RSI of a smoothed momentum (2 pole super smoother used for smoothing the momentum). It might and might not deserve the given name, but it deserves a version that works exactly the same as the original so that we all can test what exactly it does.

**This version:**

Is calculated the original way, it is producing exactly the same results as the original and has some options added:

* you can chose the price (original uses close only)
* you can chose to calculate Fisher transform of the "rocket" RSI or to see the "rocket" RSI itself
* you have 3 coloring options:

+ color changes on slope change
+ color changes on zero line cross
+ color changes on levels cross (which is what has been used as trigger for entries in the original article)

**Usage:**

You have to experiment with this indicator to find interesting settings. One is at the example picture (you can see the settings from the picture). In any case, when you set it up, you can use the color change as signal.

![](https://c.mql5.com/18/290/cb__29.png)
