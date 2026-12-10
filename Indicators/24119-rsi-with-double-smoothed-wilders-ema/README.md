# RSI with double smoothed Wilders EMA

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-01-11T14:29Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24119
- **Fichiers** : `RSI_5dsw.mq5`

> RSI with double smoothed Wilders EMA

## Description

**Theory :**

In the original RSI calculation Welles Wilder is using the "Wilder EMA" (some explanation of it can be found here : [Double Smoothed Wilder's EMA](/en/code/24108)). He never explained exactly why he was that EMA but we can guess that he was trying to reduce the number of signals for RSI (if he was to use the "regular" EMA the number of signals would be significantly bigger since EMA would make even more "nervous" RSI). This version is addressing that issue and implicitly addressing the issue of RSI flattening (when RSI becomes flat for longer periods). Instead of using "regular" Wilder's EMA for calculation, this version is using double smoothed Wilder's EMA, and that way :

* it is smoothing a bit the RSI (not too much, but the smoothness difference is noticeable and significant in a lot of cases)
* it is preventing too much flattening of the RSI (see the lower "big picture" example)

**Usage :**

It can be used as any other RSI

![](https://c.mql5.com/18/291/cb__129.png)

**PS:**

A "big picture" example showing the difference of regular RSI (gray line) and this RSI (colored line). As it is obvious, this version avoids too much "flattening" and the slope still remains reasonably smoother than the original regular RSI

[![](https://c.mql5.com/18/291/example__63.png)](https://c.mql5.com/18/291/example__62.png "https://c.mql5.com/18/79/example__16.png")
