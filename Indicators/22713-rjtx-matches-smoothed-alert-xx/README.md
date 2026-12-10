# RJTX_Matches_Smoothed_Alert_xx

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-28T13:09Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22713
- **Fichiers** : `SmoothAlgorithms.mqh`, `RJTX_Matches_Smoothed_Alert_xx.mq5`

> Indicator RJTX_Matches_Smoothed_Alert featuring alerts, emails and push notifications for smartphones. The input variables allow replacing the displayed indicator symbols

## Description

**Real author:**

Rafael Jimenez Tocino

Indicator [RJTX\_Matches\_Smoothed\_Alert](/en/code/22712) featuring alerts, emails and push notifications for smartphones. The input variables allow replacing the displayed indicator symbols

```
input uint SellSymb=171;                  // Sell symbol
input uint BuySymb=171;                   // Buy symbol
```

To replace the values of the last two inputs, use the [Wingdings font symbols](/en/docs/constants/objectconstants/wingdings) table.

The indicator uses the classes of library SmoothAlgorithms.mqh (to be copied to the <terminal\_data\_directory>\MQL5\Include folder). The use of the classes was thoroughly described in article [Averaging Price Series for Intermediate Calculations Without Using Additional Buffers](/en/articles/180).

This indicator was first implemented in MQL4 and published in the [Code Base](/en/code/14415) on December 23, 2015.

![Fig.1. Indicator RJTX_Matches_Smoothed_Alert_xx](https://c.mql5.com/18/289/picture__3.png "Fig.1. Indicator RJTX_Matches_Smoothed_Alert_xx")

Fig.1. Indicator RJTX\_Matches\_Smoothed\_Alert\_xx
