# PWMA_MTF

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:27Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23328
- **Fichiers** : `PWMA_MTF.mq5`

> Multi Time Frame Power Weighted Moving Average

## Description

The "Multi Time Frame Power Weighted Moving Average" indicator shows the [power-weighted moving average value](/en/code/21415) of different timeframes. data of three [PWMAs](/en/code/21415) of different timeframes are displayed on the price chart.

It has six input parameters:

* **Period** - calculation period
* **Power**
* **Drawing mode** - indicator drawing type

+ **Steps** - as a ladder
+ **Slope** - sloping lines

* **First PWMA timeframe** - the timeframe of the first PWMA
* **Second PWMA timeframe** - the timeframe of the second PWMA
* **Third PWMA timeframe** - the timeframe of the third PWMA

![](https://c.mql5.com/18/290/PWMA_MTF_step__1.png)

Fig.1. Multi Time Frame Power Weighted Moving Average; H4, H8 and H12 data on the H1 chart, Drawing mode = Steps

![](https://c.mql5.com/18/290/PWMA_MTF_slope__1.png)

Fig.2. Multi Time Frame Power Weighted Moving Average; H4, H8 and H12 data on the H1 chart, Drawing mode = Slope
