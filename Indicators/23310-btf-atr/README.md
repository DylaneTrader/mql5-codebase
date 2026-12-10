# BTF_ATR

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:42Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23310
- **Fichiers** : `BTF_ATR.mq5`

> The Three Bigger Time Frame ATR indicator

## Description

Three Bigger Time Frame ATR is a multi-timeframe ATR indicator. It displays three ATRs of higher timeframes on the current chart.

It has five input parameters:

* **ATR period** - ATR calculation period
* **First ATR timeframe** - timeframe for the first ATR
* **Second ATR timeframe** - timeframe for the second ATR
* **Third ATR timeframe** - timeframe for the third ATR
* **Drawing mode** - indicator drawing type

+ **Steps** - as a ladder
+ **Slope** - inclined lines connecting two neighboring bars of the calculation timeframe

![](https://c.mql5.com/18/290/BTF_ATR_step__1.png)

Fig.1. Three Bigger Time Frame ATR. H1, H3 and H6 ATRs displayed on the H1 chart, Drawing mode = Steps

![](https://c.mql5.com/18/290/BTF_ATR_slope__1.png)

Fig.2. Three Bigger Time Frame ATR. H1, H3 and H6 ATRs displayed on the H1 chart, Drawing mode = Slope
