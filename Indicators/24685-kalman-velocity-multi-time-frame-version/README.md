# Kalman velocity - multi time frame version

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-02-17T18:59Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24685
- **Fichiers** : `Kalman_velocity_7mtfd.mq5`

> Kalman velocity - multi time frame version

## Description

**Theory :**

> As it was explained here : [Kalman Filter Velocity,](/en/code/24540) as a part of calculation the "Kalman filter" indicator is calculating something that we can call velocity (or a sort of a smooth momentum). This is the multi time frame version of it.  Multi time frames are having, apart from all the standard multi time frames that can be used in metatrader 5, 3 additional "time frames" :
>
> > > * first higher time frame (first time frame higher than the current chart time frame)
> > > * second higher time frame (second time frame higher than the current chart time frame)
> > > * third higher time frame (third time frame higher than the current chart time frame)

**Usage :**

You can use the color changes as signals

![](https://c.mql5.com/18/292/cb__17.png)

[![](https://c.mql5.com/18/292/example__35.png)](https://c.mql5.com/18/292/example__34.png "https://c.mql5.com/18/81/example__16.png")
