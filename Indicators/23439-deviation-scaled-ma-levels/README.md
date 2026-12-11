# Deviation scaled MA levels

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-28T19:36Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23439
- **Fichiers** : `Deviation_scaled_MA_xlvlt.mq5`

> Deviation scaled MA with self adjusting levels

## Description

**Theory :**

Making self adjusting levels is a method that in some cases "chooses" to do the full value calculation or just to "inherit" a previously calculated value.  That implies that the basic method must have calculating method that is suitable for "inheritance". As it is normal, not all calculating methods are suitable for that. Deviation scaled moving average, as an offspring of ema (which is less known) , is suitable

**This version :**

We are using deviation scaled MA and self adjusting levels are added to it. That adds a sort of dynamic levels that are helping us to filter out some signals and to add "significant levels" to things that otherwise could not have those levels at all. All, (the main value, as well as the levels), are calculated as deviation scaled MA, hence, this is a full fledged deviation scaled ma indicator

**Usage :**

You can use the color changes as signals

![](https://c.mql5.com/18/290/cb__95.png)
