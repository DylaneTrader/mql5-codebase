# AIS Average Rank Speed

- **Catégorie** : Indicators
- **Auteur** : [Aleksej Poljakov](https://www.mql5.com/en/users/aleksej1966)
- **Publié** : 2026-10-15T11:40Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/77231
- **Fichiers** : `AIS_Average_rank_speed.mq5`

> The indicator shows the average rank-based price velocity

## Description

From time to time, traders are faced with the task of determining price volatility. This volatility can be measured in a variety of ways. This indicator employs an approach similar to the Winsorisation of a time series. All price values are sorted, after which the rates of change between the sorted values are calculated. A high result corresponds to high volatility.

A major drawback of this indicator is its insensitivity to the direction of price movement. However, it can be modified by taking the time component into account in the price values.

![](https://c.mql5.com/18/186/EURUSDH1__4.png)
