# Double smoothed EMA - floating levels (multi time frame)

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-02-07T15:50Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24516
- **Fichiers** : `Double_smoothed_EMA_tmtfm2flp.mq5`

> Double smoothed EMA - floating levels (multi time frame)

## Description

**Theory :**

Detailed description of the double smoothed EMA was posted here : [Double Smoothed EMA](/en/code/20440). This version is upgrading that code and is  adding multi time frame options. Multi time frames are having, apart from all the standard multi time frames that can be used in metatrader 5, 3 additional "time frames" :

> > * first higher time frame (first time frame higher than the current chart time frame)
> > * second higher time frame (second time frame higher than the current chart time frame)
> > * third higher time frame (third time frame higher than the current chart time frame)

It is also adding floating levels. In the options for floating levels you can chose coloring based on :
> > * outer levels cross (default)
> > * middle level cross
> > * based on slope change

**Usage :**

You can use color changes as signals

![](https://c.mql5.com/18/291/cb__243.png)

[![](https://c.mql5.com/18/291/example__211.png)](https://c.mql5.com/18/291/example__210.png "https://c.mql5.com/18/80/example__60.png")
