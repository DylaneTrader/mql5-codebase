# Rsi with Hann windowing

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2021-12-15T11:12Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/37503
- **Fichiers** : `Rsi_with_Hann.mq5`

> Rsi with Hann windowing

## Description

In his article in January 2022 issue of TASC, “(Yet Another) Improved RSI,” John Ehlers explains how he enhances the RSI by taking advantage of Hann windowing. The RSIH indicator provides a smoother calculation than the classic RSI and has a zero mean. The inherent smoothing in the computation removes the need for supplemental filtering. 

![](https://c.mql5.com/18/295/Capture_cb__50.png)

Compared to built in Rsi

[![](https://c.mql5.com/18/295/Capture__105.png)](https://c.mql5.com/18/295/Capture__104.png "https://c.mql5.com/18/101/Capture__39.png")

**Recommendations:**

* You can use it as any other Rsi indicator
* You can use (since rsi is a momentum family of indicators) the color change for possible momentum change estimation
* You can use zero crosses as an estimation of longer term "trends"
