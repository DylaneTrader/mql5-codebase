# ADXm (experiment)

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2022-04-17T10:55Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39022
- **Fichiers** : `ADXm_dexperimentr.mq5`

> ADXm (experiment)

## Description

There are a couple of versions of this indicator already existing in the code base. Some versions can be found at following links :

- [ADXm smoothed](/en/code/20642)
- [ADXm Smoothed - MTF'](/en/code/20643)
- [VHF adaptive ADXm](/en/code/22650)
- [ADXm (vhf adaptive)](/en/code/17851)
- [ADXm](/en/code/17050)

As it can bee seen from the already published versions, one of the small (possible) issues of ADXm is the fact that it (in the times of ranging market) it tends to be "nervous". Some smoothed versions were made to address that, and this one can do that too but in an unexpected way : by applying ADXm calculation to itself, instead of using some conventional smoothing methods. The results seem to be usable, hence posting the indicator here

![](https://c.mql5.com/18/295/Capture_cb__60.png)

[![](https://c.mql5.com/18/295/Capture__129.png)](https://c.mql5.com/18/295/Capture__128.png "https://c.mql5.com/18/103/Capture__11.png")

**Recommendations:**

* you can use color changes as indication of momentum / trend change
* you can use zero line crosses in a same manner

PS: when using the ADXm of ADXm (double) mode, the values are changed (slopes are not, but values are). In that case, if you are using levels as an indicator of trend change, adjust the levels to modified values
