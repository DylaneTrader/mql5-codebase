# Liquidity Sweep H4 - M15 (Swing Highs and Lows) / MQL5

- **Catégorie** : Experts
- **Auteur** : [Osmar Sandoval Espinosa](https://www.mql5.com/en/users/osmarsandovalespinosa)
- **Publié** : 2026-03-23T13:23Z
- **Mis à jour** : 2026-09-11T10:07Z
- **Source** : https://www.mql5.com/en/code/68951
- **Fichiers** : `Sweep_H4-M15.mq5`

> This Expert Advisor (EA) is designed to detect swing highs and lows on the H4 timeframe, then wait for sweeps (liquidity grabs) on the M15 timeframe to trigger buy/sell trades with defined risk management.

## Description

**EA**

This Expert Advisor is built to identify swing highs and lows on the H4 timeframe and then monitor the M15 chart for liquidity sweeps. When a sweep occurs—meaning price closes beyond a swing level while temporarily breaching it—the EA automatically places a buy or sell trade. It calculates lot size based on a fixed monetary risk, stop-loss distance, and tick value, ensuring consistent risk management. The system also annotates trades visually by drawing arrows on the chart, making it easier to track executed signals.

The EA maintains arrays of swing highs and lows, dynamically updating them as new H4 candles confirm fresh swing points or as M15 sweeps invalidate existing ones. It uses helper functions to fetch candle data, manage arrays, and calculate lot sizes.

**GRAPICH EXAMPLE**

**![Sweep](https://c.mql5.com/18/176/SWEEP.png "Sweep")**

**RESULTS (EUR/USD Range = 21, sl\_points = 1500, RR=0.2)**

![](https://c.mql5.com/18/177/image1.png)
