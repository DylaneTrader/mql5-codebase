# Ocean theory - natural market slope

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2020-07-26T17:20Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/30331
- **Fichiers** : `ocn_-_nms.mq5`

> Ocean theory - natural market slope

## Description

**Theory :**

* Ocean series of indicators were originally created by Jim Sloman (the theory) and Pat Raffalovich (the coder) - additional information can be obtained in Jim Sloman's book
* Natural market slope is an indicator that combines :

+ Natural market slope period linear regression slopes (weighted by appropriate coefficients) into a single "market slope"
+ Prices can be additionally pre-smoothed vi TEMA (triple ema)

- Even though usually adding pre-smoothing adds lag, using TEMA in this case works very well (default values are using almost insignificant lag)

**Usage :**

* As any usual slope / momentum indicator

+ You can use the color change of the indicator as an indication of momentum change
+ You can use the zero cross  of the indicator as an indication of "trend" change

![](https://c.mql5.com/18/293/Capture_cb__17.png)

[![](https://c.mql5.com/18/293/Capture__69.png)](https://c.mql5.com/18/293/Capture__68.png "https://c.mql5.com/18/92/Capture__6.png")
