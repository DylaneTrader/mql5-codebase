# ATR

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-05-01T11:12Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/25402
- **Fichiers** : `ATR.mq5`

> Average true range

## Description

This one is for the "purists"

The way how the code example provided with metatrader 5 calculates ATR (Average True Range) is, for the sake of speed of execution, using the approximation of what should be a simple moving average (SMA) of TR (True Range). While it produces results very, very similar to simple moving averages, it is still not it. This version is doing that (calculating without an approximation) and it is doing it without slowing down either - the speed of execution will be the same for any period calculated. And it does not require any additional buffer allocation

![](https://c.mql5.com/18/292/cb__71.png)

[![](https://c.mql5.com/18/292/example__144.png)](https://c.mql5.com/18/292/example__143.png "https://c.mql5.com/18/83/example.png")
