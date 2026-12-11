# Vervort's crossover - histogram version

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-12-19T14:42Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23741
- **Fichiers** : `Vervoort_Crossover_histo.mq5`

> Vervort's crossover - histogram version

## Description

**Theory :**

> > > Sylvain Vervoort's article in May 2008 issue of TASC , "The Quest For Reliable Crossovers," describes a trading system based on three functions: the triple exponential moving average (TMA), the heikin-ashi close (haC), and the "typical price" (TypicalPrice). Vervoort's strategy trades the crossover of the typical price and heikin-ashi TMAs

In order to make it easier to spot the trend changes, this version is made as a separate window histogram indicator

**Usage :**

You can use color changes as signals

![](https://c.mql5.com/18/291/cb__39.png)

**PS:**

The Vervoort's crossover indicator "counts" ion the lag of the heiken ashi "average: price, hence, if you re changing that some more experimenting with periods and different price types is advised. For the sake of being be to experiment the full set of heiken ashi prices is provided :

* Heiken ashi close
* Heiken ashi open
* Heiken ashi high
* Heiken ashi low
* Heiken ashi median
* Heiken ashi typical
* Heiken ashi weighted
* Heiken ashi average
* Heiken ashi median body
* Heiken ashi trend biased price
