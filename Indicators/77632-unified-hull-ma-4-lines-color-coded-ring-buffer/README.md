# Unified Hull MA (4 Lines, Color-Coded, Ring Buffer)

- **Catégorie** : Indicators
- **Auteur** : [Chukwudi John Weekes](https://www.mql5.com/en/users/alfonsogolden)
- **Publié** : 2026-09-23T16:03Z
- **Mis à jour** : 2026-09-24T06:04Z
- **Source** : https://www.mql5.com/en/code/77632
- **Fichiers** : `UnifiedHullMA.mq5`

> Hull Moving Average indicator displaying four periods on a single chart, colour-coded by direction (green for rising, red for falling, grey for flat). Implemented with a ring buffer and incremental running-sum math, so memory and CPU use remain constant regardless of chart history length. Buffer layout is documented and stable, making the indicator suitable for use with iCustom() from EAs. Supports 2, 3, or 4 Hull lines depending on configuration.

## Description

Hull Moving Average indicator displaying four periods on a single chart, colour-coded by direction (green for rising, red for falling, grey for flat). Implemented with a ring buffer and incremental running-sum math, so memory and CPU use remain constant regardless of chart history length. Buffer layout is documented and stable, making the indicator suitable for use with iCustom() from EAs. Supports 2, 3, or 4 Hull lines depending on configuration.

![Unified Hull MA ](https://c.mql5.com/18/558/EURUSDH1__1.png "Unified Hull MA ")
