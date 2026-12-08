# 3rd Generation Moving Average MT5

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2025-01-29T15:23Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/55327
- **Fichiers** : `3rdGenMA.mq5`

> 3rd Generation Moving Average is an advanced version of the standard moving average (MA) indicator for MetaTrader. It implements a rather simple lag-reducing procedure based on the longer MA period. The method was first described by M. Duerschner in his article Gleitende Durchschnitte 3.0 (in German). The presented version uses λ = 2, which provides the best possible lag-reducing. Higher λ increases similarity with the classic moving average. The indicator is available for both MT4 and MT5. It does not require using any DLL

## Description

3rd Generation Moving Average is an advanced version of the standard moving average (MA) indicator for MetaTrader. It implements a rather simple lag-reducing procedure based on the longer MA period. The method was first described by M. Duerschner in his article Gleitende Durchschnitte 3.0 (in German). The presented version uses λ = 2, which provides the best possible lag-reducing. Higher λ increases similarity with the classic moving average. The indicator is available for both MT4 and MT5. It does not require using any DLL.

Input parameters

MA\_Period (default = 50) — a period of the 3rd generation moving average.

MA\_Sampling\_Period (default = 220) — a sampling period of the 3rd generation moving average. Should be at least 4 times greater than MA\_Period.

MA\_Method (default = MODE\_EMA) — method of the moving average.

MA\_Applied\_Price (default = PRICE\_TYPICAL) — applied price for the moving average.

![](https://c.mql5.com/18/158/3rd-Generation-Moving-Average__1.png)

As you see, the 3rd Generation MA (red line) offers slightly less lag than the conventional EMA (blue line) and reacts to the price changes faster. Unfortunately, it is still prone to lag and may produce false signals. You can use the 3rd Generation Moving Average Forex indicator the same as the standard moving average — to detect the current trend direction.
