# Dynamic pivots - any time frame

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2021-11-29T18:12Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/37318
- **Fichiers** : `Dynamic_pivots_0any_time_frame9.mq5`

> Dynamic pivots - any time frame

## Description

Based on the Austin Passamonte's idea , this indicator calculates pivots for any time frame (provided that the chosen time frame is higher than the chart time frame).

Two modes of calculation :

* original (when it calculates as in the  Austin Passamonte's idea)
* or alternate mode (when it is more support / resistance inclined)

![](https://c.mql5.com/18/295/Capture_cb__42.png)

[![](https://c.mql5.com/18/295/Capture__85.png)](https://c.mql5.com/18/295/Capture__84.png "https://c.mql5.com/18/101/Capture__22.png")

**Recommendations:**

* Use it as any other pivots
* Since the code is optimized (only last bar calculated on new ticks), it can easily be used from any other code via iCustom()
