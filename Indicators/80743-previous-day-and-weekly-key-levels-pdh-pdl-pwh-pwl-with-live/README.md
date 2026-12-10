# Previous Day and Weekly Key Levels (PDH/PDL/PWH/PWL) with Live Distance HUD

- **Catégorie** : Indicators
- **Auteur** : [Shahzaib Muhammad Munir](https://www.mql5.com/en/users/172472103)
- **Publié** : 2026-12-09T16:09Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80743
- **Fichiers** : `SQ_Key_Levels_PDH_PDL_HUD.mq5`

> Plots Previous Day High/Low/Midpoint (PDH/PDL/PDM), Daily Open (DO), and Previous Week High/Low (PWH/PWL) with non-repainting closed-bar breakout arrows and a DPI-aware live HUD.

## Description

[![](https://c.mql5.com/18/564/SQ_Key_Levels_Chart_CodeBase__2.png)](https://c.mql5.com/18/564/SQ_Key_Levels_Chart_CodeBase__1.png "https://c.mql5.com/18/564/SQ_Key_Levels_Chart_CodeBase__1.png")

Previous Day and Weekly Key Levels (PDH/PDL/PWH/PWL) is a lightweight, non-repainting MetaTrader 5 indicator that plots key institutional reference levels directly on intraday charts alongside a clean, HiDPI-scaled live HUD.

Designed to work cleanly across Forex pairs, Metals (XAUUSD), Indices, Crypto, and CME Micro Futures (MES, MNQ, MYM) with selectable Pips, Points, or Native Tick Size distance display.

Key Features:

- Previous Day Levels: Automatically plots Previous Day High (PDH), Previous Day Low (PDL), and Previous Day 50% Midpoint (PDM) with right-edge price labels.

- Daily Open & Weekly Structure: Displays the current Daily Open (DO) bias line plus Previous Week High (PWH) and Previous Week Low (PWL), automatically offsetting labels when weekly and daily levels coincide.

- Non-Repainting Breakout Signals: Evaluates strictly completed candles on intraday timeframes to mark bullish PDH breakouts and bearish PDL breakdowns via standard indicator buffers (optional First Breakout Per Side Per Day filter).

- Live DPI-Aware HUD: Shows real-time distance to PDH and PDL, current bias relative to Daily Open, today's range as a percentage of the previous day's range, weekly zone status, and live spread. Scales cleanly on both 96-DPI Windows and Retina/HiDPI displays.

- Optional Alerts: Built-in MT5 Popup and Mobile Push notifications on live closed-bar PDH/PDL breakouts (disabled by default).

Main Input Parameters:

- Key Levels Display: Toggle PDH/PDL, PDM (50% Eq), Daily Open (DO), PWH/PWL, and Right-Edge Price Labels individually.

- Distance Unit Mode: Auto Pips (Forex/Metals), Raw Points (\_Point), or Native Tick Size (Futures/Indices).

- Breakout Arrows: Toggle arrows, First Breakout Only filter, and Arrow Offset distance.

- Styling & HUD: Customizable colors for every level, HUD X/Y offsets, and unique chart object prefix.

- Alerts: Optional Popup and Push alerts on confirmed bar close.
