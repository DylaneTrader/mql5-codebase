# Time Segmented Volume (TSV)

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2023-01-01T16:40Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/42000
- **Fichiers** : `Time_Segmented_Volume.mq5`

> Based on the original Time Segmented Volume (TSV) developed by Worden Brothers, Inc.

## Description

This indicator is based on the original “**Time Segmented Volume (TSV)**” developed by *Worden Brothers, Inc*. However, I added an extra few features to this one.

One can choose the price to be applied, instead of only having the default close price used by the original.

One can also choose which volume weighting to use, including a pseudo-volume based on true range, or no volume weighting at all.

The indicator displays two moving averages, one being the default *simple moving average* as the original, and the other being an *exponential moving average*, which reacts faster.

> ![](https://c.mql5.com/18/296/TSV_EURUSDH1_MT5__1.png) ![](https://c.mql5.com/18/296/5803538911124__1.png) ![](https://c.mql5.com/18/296/1480955204593__1.png)

The code uses conditional compilation and will compile on both MQL4 and MQL5.

Please note that all my *CodeBase* publications’ source code are now also available in “Public Projects” tab of *MetaEditor* under the name “FMIC”.
