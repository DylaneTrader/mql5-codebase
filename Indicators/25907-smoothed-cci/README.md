# Smoothed CCI

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-06-23T13:40Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/25907
- **Fichiers** : `CCI_kdouble_smoothed_Wilders_EMAzszl7.mq5`

> Smoothed CCI

## Description

Original CCI (Commodity Channel Index) is calculated using what is known as mean absolute deviation. This version is using standard deviation instead. Also, in order to make it less "nervous" (which is probably one of the greatest reasons why CCI is not more popular than it is now), pre-smoothing using double smoothed Wilders EMA added and signals are generated on zero crosses

![](https://c.mql5.com/18/292/cb__91.png)

[![](https://c.mql5.com/18/292/example__184.png)](https://c.mql5.com/18/292/example__183.png "https://c.mql5.com/18/83/example__20.PNG")

PS: it is one in the "need-for-speed" series - suitable for usage using custom calls. Setting the ema period to <=1 will produce something similar to "regular" CCI, but do not confuse it with it : since in this one standard deviation is used, it is not and will not be the same as the built in CCI
