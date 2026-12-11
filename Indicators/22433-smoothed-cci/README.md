# Smoothed_CCI

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:21Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22433
- **Fichiers** : `Smoothed_CCI.mq5`

> Smoothed CCI indicator

## Description

Smoothed CCI indicator.

It has ten input parameters:

* **CCI period** - calculation period
* **Applied price**
* **Use pre-smoothing** - use preliminary smoothing (smoothing of prices used to calculate the indicator)
* **Pre-smoothing period** - preliminary smoothing period
* **Pre-smoothing method** - preliminary smoothing method
* **Use post-smoothing** - use resulting smoothing (smoothing of the preliminarily calculated indicator)
* **Post-smoothing period** - resulting smoothing period
* **Post-smoothing method** - resulting smoothing method
* **Overbought** - overbought level
* **Oversold** - oversold level

Smoothed CCI as compared to standard one, default periods and methods values

![](https://c.mql5.com/18/288/Smoothed_CCI_n_n_cci__1.png)

Fig. 1. Smoothed CCI, Use pre-smoothing = No, Use post-smoothing = No

![](https://c.mql5.com/18/288/Smoothed_CCI_y_n_cci__1.png)

Fig. 2. Smoothed CCI, Use pre-smoothing = Yes, Use post-smoothing = No

![](https://c.mql5.com/18/288/Smoothed_CCI_n_y_cci__1.png)

Fig. 3. Smoothed CCI, Use pre-smoothing = No, Use post-smoothing = Yes

![](https://c.mql5.com/18/288/Smoothed_CCI_y_y_cci__1.png)

Fig. 4. Smoothed CCI, Use pre-smoothing = Yes, Use post-smoothing = Yes
