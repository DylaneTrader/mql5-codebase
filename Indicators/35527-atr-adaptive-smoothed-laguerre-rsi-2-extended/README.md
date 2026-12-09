# ATR adaptive smoothed Laguerre RSI 2 (extended)

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2021-07-04T11:35Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/35527
- **Fichiers** : `ATR_adaptive_smoothed_Laguerre_RSI_2.mq5`

> ATR adaptive smoothed Laguerre RSI 2 (extended)

## Description

Original of this one was posted here : [ATR adaptive smooth Laguerre RSI](/en/code/22730). This version is a version that is a part of optimization

- atr calculation is done internally (not using built in atr)
- smoothing is done using built in averages functions though - simply to allow more smoothing modes

![](https://c.mql5.com/18/295/Capture_cb__3.png)

[![](https://c.mql5.com/18/295/capture__9.png)](https://c.mql5.com/18/295/capture__8.png "https://c.mql5.com/18/98/capture__8.png")

**Recommendations:**

* Since the false signals are lessened in this smoothed version, you can use it like any other RSI and Laguerre RSI indicator - but with less false signals
