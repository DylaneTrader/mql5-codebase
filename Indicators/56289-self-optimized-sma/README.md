# Self Optimized SMA

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2025-02-21T09:07Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/56289
- **Fichiers** : `AMA.mq5`

> The indicator plots two lines. The lower line is calculated based on the latest SMA period that caused a bounce up. The upper line is calculated based on the latest SMA period that caused a bounce down.

## Description

### The algorithm

> At every bar the indicator checks all SMA periods ranging from MIN\_PERIOD to MAX\_PERIOD to find which one caused the most recent bounce(either up or down). If nothing found it leaves that bar empty.

### What is the purpose?

> The indicator is meant to detect market momentum. Wherever you find both upper and lower line to be non-empty you expect range bound behaviour.

### Too much processing needed

> The indicator requires heavy processing. So choosing too wide ranges of MA period to be scanned for larger lookback bars or changing SMA to more sophisticated MA methods will cause the indicator to load too late. Anyway when loaded you will have to update latest bar only.
>
> [![SMA with optimized period](https://c.mql5.com/18/159/XAUEURH1__2.png "SMA with optimized period")](https://c.mql5.com/18/159/XAUEURH1__1.png "https://c.mql5.com/18/159/XAUEURH1__1.png")
