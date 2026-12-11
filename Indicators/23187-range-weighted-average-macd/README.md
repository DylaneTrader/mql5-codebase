# Range weighted average MACD

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-11T18:35Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23187
- **Fichiers** : `Range_weighted_average_MACD.mq5`

> Range weighted average MACD

## Description

**Theory:**

Strictly speaking MACD is a (as defined by Gerald Appel, who invented it) difference of fast and slow EMA and then a signal line (which is also EMA) is calculated for such a difference.

**This version:**

This indicator is not using EMA for MACD calculation but is using range weighted average (published here : [Range Weighted Average](/en/code/23186) with some more explanation) and is using range weighted average for signal line too (making it a sort of "all range weighted average" MACD).

**Usage:**

You can use it in all the usual ways how MACD indicators are used, Color changes added on MACD to signal line crosses and OSMA is displayed as a filled zone in order to facilitate the reading of the MACD.

![](https://c.mql5.com/18/290/cb__23.png)
