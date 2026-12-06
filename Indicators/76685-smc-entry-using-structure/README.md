# SMC Entry Using structure

- **Catégorie** : Indicators
- **Auteur** : [Asma Batool](https://www.mql5.com/en/users/asma381)
- **Publié** : 2026-08-29T10:09Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/76685
- **Fichiers** : `smc_entry.mq5`

> Market Structure & Smart Trade Tracker (MT5) An advanced all-in-one Smart Money Concepts (SMC) indicator that combines automated market structure mapping, momentum heatmap candles, and institutional trade execution tracking.

## Description

![entry](https://c.mql5.com/18/183/Wall_Street_30M5.png "entry")

1. **Left-Side Multi-Timeframe & Trade Setup Panel**:

   * **Header**: Live Symbol and real-time Bid Price in the same top row.
   * **Multi-TF Structure Section (M1, M5, M15, M30, H1)**: Displays each timeframe's current structure status (BOS / Choch / Swing Formed) with exact breakout prices.
   * **Current Setup Details Section**: Formatted  **vertically line-by-line** (not crowded into a single line):

     + Setup Status (Active or Completed)
     + Direction (BUY or SELL)
     + Entry Price
     + Stop Loss Price with pip risk
     + TP1 Price with 1:1 pip reward
     + TP2 Price with 1:2 pip reward
     + TP3 Price with 1:3 pip reward
     + Net Pips Captured
