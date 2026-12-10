# Market mode

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-01-03T19:00Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23991
- **Fichiers** : `Market_mode.mq5`

> Market mode

## Description

**Theory :**

John Ehlers uses bandpass filter (originally published here : [Bandpass Filter](/en/code/23990)) to calculate what can be called a "market mode". The method used for that is to calculate an average of peaks and valleys and if the bandpass filter is above or bellow those levels, the market mode is determined with relative position to those levels

**Usage :**

You can use the color change as signals

![](https://c.mql5.com/18/291/cb__101.png)
