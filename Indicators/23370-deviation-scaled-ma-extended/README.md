# Deviation scaled MA - extended

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-24T17:15Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23370
- **Fichiers** : `Deviation_scaled_MA_qextendeda.mq5`

> Deviation scaled MA - extended

## Description

**Theory :**

The original of deviation scaled ma was originally published here : [Deviation Scaled MA](/en/code/21897) with some more explanation. That original is using what Ehlers calls a "filer" which is simply a difference between close and a close of 2 bars ago. That is all OK - as long as you use close price ... or as long as you use it to smooth price ...

**This version :**

It corrects the usage of filter and makes it possible to apply deviation scaled MA to any value (does not matter if it is a price or some other value)

**Usage :**

It can be used as any other average now

![](https://c.mql5.com/18/290/cb__61.png)
