# Filtered deviation scaled MA

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-24T18:22Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23371
- **Fichiers** : `Filtered_Deviation_scaled_MA.mq5`

> Filtered deviation scaled MA

## Description

**Theory :**

Deviation scaled MA tends to be a "fast" average, but if you attempt to use the slope change of it as signals, then you can run into a lot of false signals when the market is ranging

**This version :**

It is adding filter to deviation scaled average in order to lessen the number of signals on slope change. Setting the filter size to 0 turns the filter off

**Usage :**

The usual way how average type indicators are used, with an addition of using the filter. Some experimenting with the filter size and period is advised prior to using it for trading decisions

![](https://c.mql5.com/18/290/cb__63.png)
