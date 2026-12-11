# Highest high & lowest low support resistance

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-25T16:10Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23378
- **Fichiers** : `Highest_high_-_lowest_low_SR.mq5`

> Highest high & lowest low support resistance

## Description

**Theory :**

This is an old idea : using the highest high and lowest low as support resistance.

**This version :**

It is combining two highest high & lowest low calculations. The "slow" channel formed that way is treated as the "trend" determining channel. The "fast" channel is is the short term channel drawn within the "main" longer term channel. That way you have a combination of fast and slow estimations of SR and short term trends within the current trend. Of course, the estimation of the trend is based on highest high & lowest low, and even though it does not repaint, it is to be used as any normal trend based on such values

**Usage :**

The "fast" channel  can be used for short term support resistance (or targets for exits - depending on your trading strategy). Same can be done using long term channel.

![](https://c.mql5.com/18/290/cb__87.png)

**PS:** the "big picture" example

[![](https://c.mql5.com/18/290/example__23.png)](https://c.mql5.com/18/290/example__22.png "https://c.mql5.com/18/77/example__10.png")
