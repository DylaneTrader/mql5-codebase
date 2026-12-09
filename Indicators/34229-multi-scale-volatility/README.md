# multi-scale volatility

- **Catégorie** : Indicators
- **Auteur** : [Yoshihiro Nakata](https://www.mql5.com/en/users/yossy_nkt)
- **Publié** : 2021-05-10T12:39Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/34229
- **Fichiers** : `multiscale_volat.mq5`

> This indicator summarizes the volatility of multiple periods.

## Description

This indicator summarizes the volatility of multiple periods.the  periods used are 3, 4, 5, 6, 8, 10, and 13.

![ms_volat](https://c.mql5.com/18/194/multiscale_volat__1.png "ms_volat")

**Display:**

* red bold line —  summarized the volatility.
* red line — volatility of lag 3.
* orange line — volatility of lag 4.
* gold line — volatility of lag 5.
* green line — volatility of lag 6.
* turquoise line — volatility of lag 8.
* sky blue line — volatility of lag 10.
* blue line — volatility of lag 13.

**Settings:**

* smoothing period (default value = 14).

**Features:**

 The difference is obvious when compared to the general lag 1 volatility.
