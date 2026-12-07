# CVD (Cumulative Volume Delta)

- **Catégorie** : Indicators
- **Auteur** : [Salman Soltaniyan](https://www.mql5.com/en/users/salmansoltaniyan)
- **Publié** : 2025-11-01T18:46Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/65527
- **Fichiers** : `CVD_MT5_v3_m1_codebase.mq5`

> Lightweight CVD (Cumulative Volume Delta) for MT5 M1-based, shows buy/sell pressure as candles with optional resets.

## Description

Lightweight, open-source CVD indicator for MetaTrader 5. It visualizes net buying vs selling pressure as CVD candles in a separate window — a simple start for volume and order flow analysis.

## What it does

* Computes and plots CVD on your chart using M1 data (free version)
* Optional reset on timeframe boundaries (or never reset)
* Works on any symbol and timeframe

## How it’s calculated (free version)

* For each M1 candle: direction = sign(close − open)
* Volume delta = direction × tick\_volume
* CVD = cumulative sum of volume deltas
* Plotted as candles (open/close = previous/current CVD)

## Inputs

* InpResetPeriod (ENUM\_TIMEFRAMES): timeframe to reset CVD (e.g., H1, D1)
* InpNoReset (bool): set true to never reset

## Install

1. Copy CVD\_MT5\_v3\_m1\_codebase.mq5 to: MQL5/Indicators
2. Compile in MetaEditor (F7) or restart MetaTrader 5
3. Attach from Navigator → Indicators

## Tips & troubleshooting

* First run may need MT5 to download M1 history. Be patient; scrolling the chart or changing timeframe can help MT5 fetch data.
* If CVD doesn’t update, ensure your symbol/timeframe has M1 history available.
* For slow terminals, try less busy symbols or fewer open charts.

[![CVD](https://c.mql5.com/18/170/Capture__1.jpg "CVD")](https://c.mql5.com/18/170/Capture.jpg "https://c.mql5.com/18/170/Capture.jpg")
