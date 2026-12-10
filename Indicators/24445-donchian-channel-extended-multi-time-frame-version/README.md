# Donchian channel - extended, multi time frame version

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-02-01T11:40Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24445
- **Fichiers** : `Donchian_channel_rsllgmtfb.mq5`

> Donchian channel - extended, multi time frame version

## Description

**Theory :**

The "regular" version, with detailed description was posted here : [Donchian Channel - Extended](/en/code/24319) . This version is adding multi time frame property to the indicator

**Usage :**

It can be used the same way as the original. Multi time frames are having, apart from all the standard multi time frames that can be used in metatrader 5, 3 additional "time frames" :

> > * first higher time frame (first time frame higher than the current chart time frame)
> > * second higher time frame (second time frame higher than the current chart time frame)
> > * third higher time frame (third time frame higher than the current chart time frame)

Keep in mind that the indicator is searching time frames regardless if they are displayed on the periodicity bar or not. So it can "chose" time frame that is not displayed as a button at the periodicity bar

![](https://c.mql5.com/18/291/cb__213.png)

[![](https://c.mql5.com/18/291/example__155.png)](https://c.mql5.com/18/291/example__154.png "https://c.mql5.com/18/80/example__32.png")
