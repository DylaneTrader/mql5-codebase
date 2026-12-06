# Spread and Tick Velocity Monitor

- **Catégorie** : Indicators
- **Auteur** : [Gerardo Lopez Martinez](https://www.mql5.com/en/users/glminversiones)
- **Publié** : 2026-11-16T18:32Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79671
- **Fichiers** : `VQ_Spread_Tick_Velocity_Monitor.mq5`

> Lightweight real-time HUD for MetaTrader 5 that monitors live spread (points and pips), session Min/Avg/Max spread, and tick arrival velocity (ticks/sec and ticks/min) with automatic market regime classification.

## Description

> **Spread & Tick Velocity Monitor** is a lightweight, non-intrusive on-chart HUD designed to measure real-time execution conditions in MetaTrader 5.
>
> **How it works & how to interpret it:**
>
> * **Live Spread:** Displays the current broker spread in both points and pips, alongside rolling session Min / Avg / Max values. Color changes from green (normal) to amber (warning) or red (critical) when thresholds are exceeded.
> * **Tick Velocity:** Uses a circular ring buffer (GetTickCount64() ) and a 250 ms timer to calculate short-term tick speed (ticks/sec ) and 1-minute volume rate (ticks/min ).
> * **Market Regime:** Classifies activity into QUIET , NORMAL , HIGH VELOCITY , or NEWS SPIKE  so traders can avoid illiquid rollovers or high-slippage news bursts.
>
> **Input Parameters:**
>
> * InpSpreadWarnPts  *(default: 25)* — Spread threshold in points to trigger the amber warning color.
> * InpSpreadCritPts  *(default: 45)* — Spread threshold in points to trigger the red critical alert color.
> * InpHighVelTps  *(default: 4.0)* — Ticks/second threshold for HIGH VELOCITY  status.
> * InpSpikeVelTps  *(default: 10.0)* — Ticks/second threshold for NEWS SPIKE  status.
> * InpBurstWindowSec  *(default: 10)* — Rolling time window in seconds used to compute ticks/second.
> * InpCorner  *(default: CORNER\_RIGHT\_UPPER)* — Chart corner where the HUD is anchored.
> * InpXOffset  / InpYOffset  *(default: 18 / 24)* — Horizontal and vertical pixel offsets from the selected corner.
> * InpBgColor  / InpBorderColor  / InpTextColor  — Customizable HUD background, border, and text colors.

![Input parameters](https://c.mql5.com/18/561/preview_1.png "Input parameters")![Spread and Tick Velocity HUD on chart](https://c.mql5.com/18/561/preview_2.png "Spread and Tick Velocity HUD on chart")
