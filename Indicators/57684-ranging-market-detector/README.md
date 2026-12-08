# Ranging Market Detector

- **Catégorie** : Indicators
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2025-03-30T22:50Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/57684
- **Fichiers** : `Ranging_Market_Detector.mq5`

> An indicator which attempts to highlight a ranging market area

## Description

This is an effort to build an indicator that highlights a ranging market period with a standard object that uses a dynamic anchor point. The detection is non lagging, and has two modes of operation - it can determine a range based on a point threshold, or it can determine the range dynamically with ATR and a multiplier. By default it is using ATR as it seems to be fit for this purpose. A pseudo chart is created separate from the original chart so that the candles within the range are also colored differently. The logic used to determine a range is very simple. There are customizable inputs to define the ATR period and multiplier so that you can define what a market range means to you personally. Sometimes a ranging market means something different to different people. A longterm trader might prefer to ignore a lot a market activity, while a scalper might prefer to acknowledge smaller ranges.

[![market ranges](https://c.mql5.com/18/160/ranges__1.PNG "market ranges")](https://c.mql5.com/18/160/ranges.PNG "https://c.mql5.com/18/160/ranges.PNG")
