# MACD_MFI

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-01-02T14:31Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23150
- **Fichiers** : `MACDfMFI.mq5`, `SmoothAlgorithms.mqh`

> The MFI indicator (Money Flow Index) applied over MACD (Moving Average Convergence/Divergence) provides a visual presentation of the current price divergence

## Description

**Original author:**

[Lukashuk Viktor](/en/users/lukas1)

The [MFI](https://www.metatrader5.com/en/terminal/help/indicators/volume_indicators/mfi "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/rsi") indicator (Money Flow Index) applied over [MACD](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/macd "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/macd") (Moving Average Convergence/Divergence) provides a visual presentation of the current price divergence.

In addition to divergences, MACD provides a superb display of reversals on minor periods, such as 1, 5 and 15 min. Intersection of the MACD signal line and MFI can serve as an additional signal to open a trade. MFI line color changes after such an intersection.

Input parameters contain the MACD histogram and MFI parameters, as well as caliber - the RSI scaling factor. This factor has been added due to a large variation of MACD values on different timeframes. So, "caliber" for 15 minute EURUSED is about 4, for daily TF "caliber" = 20, for M1 "caliber" =0.5.

The indicator uses the CMoving\_Average class from the SmoothAlgorithms.mqh library. The class is described in detail in the article [Averaging Price Series for Intermediate Calculations Without Using Additional Buffers](/en/articles/180).

![Fig.1. The MACD_MFI indicator](https://c.mql5.com/18/290/picture__11.png "Fig.1. The MACD_MFI indicator")

Fig.1. The MACD\_MFI indicator
