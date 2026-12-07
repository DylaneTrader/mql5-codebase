# WaveTrend Oscillator Cross Dots

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-12-07T09:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80655
- **Fichiers** : `WaveTrend_Oscillator.mq5`

> WaveTrend oscillator with OB/OS levels and cross dots in extreme zones.

## Description

![WaveTrend Oscillator Cross Dots on XAUUSD M15](https://c.mql5.com/18/563/WaveTrend_Oscillator.png "WaveTrend Oscillator Cross Dots on XAUUSD M15")

WaveTrend is a smoothed channel-index oscillator. WT1 is the fast line and WT2 is its 4-period average. A dot is drawn when WT1 crosses WT2 inside the oversold zone (buy) or the overbought zone (sell). You can switch this to show every cross.

Inputs: Channel length, Average length, OB and OS levels, Only extremes, alerts, push.

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.
