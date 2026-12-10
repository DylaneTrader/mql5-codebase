# CCI - Hull pre-filtered

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-01-23T15:14Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24290
- **Fichiers** : `CCI_fHullz.mq5`

> CCI - standard deviation based using Hull for prices pre-filtering

## Description

Theory :

CCI (commodities Channel Index) is calculated using mean absolute deviation. This version is deviation from that and is using standard deviation instead of using mean deviation. Also, in ordet to filter out some signals on the cci slope change, it is adding Hull moving average as a mean to pre-filter the prices prior to be used in CCI calculation

Usage :

You can use it as any "normal" CCI, except that it should have far less signals when crisscrossing the zero line

![](https://c.mql5.com/18/291/cb__161.png)
