# Skyscraper

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-10-25T18:37Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22177
- **Fichiers** : `Skyscraper.mq5`

> A trend indicator of NRTR type with an additional middle line

## Description

**Real author:** TrendLaboratory

A trend indicator of NRTR type with an additional middle line.

```
//+----------------------------------------------+
//| Indicator input parameters                   |
//+----------------------------------------------+
input uint    Length=10;             // ATR period
input double  Kv=0.9;                // Indicator sensitivity factor
input double  Percentage=0;          // Middle line approaching the extreme lines
input Method  HighLow=MODE_HighLow;  // Indicator calculation by High/Low or Close
```

![Fig. 1. Skyscraper](https://c.mql5.com/18/287/picture__3.png "Fig. 1. Skyscraper")

Fig. 1. Skyscraper
