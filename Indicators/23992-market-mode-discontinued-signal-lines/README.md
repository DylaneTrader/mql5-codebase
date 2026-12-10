# Market mode - discontinued signal lines

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-01-03T19:03Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23992
- **Fichiers** : `Market_mode_cdsl9.mq5`

> Market mode - discontinued signal lines

## Description

**Theory :**

John Ehlers uses bandpass filter (originally published here : [Bandpass Filter](/en/code/23990)) to calculate what can be called a "market mode". The method used for that is to calculate an average of peaks and valleys and if the bandpass filter is above or bellow those levels, the market mode is determined with relative position to those levels. This version changes that and uses discontinued signal lines for significant levels instead.

**Usage :**

You can use the color change as signals

![](https://c.mql5.com/18/291/cb__103.png)
