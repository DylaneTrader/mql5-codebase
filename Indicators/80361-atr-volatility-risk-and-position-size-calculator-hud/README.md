# ATR Volatility Risk and Position Size Calculator HUD

- **Catégorie** : Indicators
- **Auteur** : [Meng Chang Chen](https://www.mql5.com/en/users/cmc233)
- **Publié** : 2026-12-01T17:54Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80361
- **Fichiers** : `ApexDesk_ATR_Risk_Lot_Sizer.mq5`

> Zero-DLL on-chart HUD that calculates ATR-based Stop-Loss/Take-Profit distances and broker-normalized lot sizes across 3 configurable risk tiers.

## Description

[![ATR Volatility Risk and Position Size Calculator HUD on XAUUSD](https://c.mql5.com/18/563/codebase_atr_sizer_live__1.png "ATR Volatility Risk and Position Size Calculator HUD on XAUUSD")](https://c.mql5.com/18/563/codebase_atr_sizer_live.png "https://c.mql5.com/18/563/codebase_atr_sizer_live.png")

ATR Volatility Risk and Position Size Calculator HUD is a lightweight, zero-DLL MetaTrader 5 indicator that computes volatility-calibrated Stop-Loss and Take-Profit distances from ATR(N) alongside exact broker-normalized lot sizes for three configurable risk tiers (default: 0.5%, 1.0%, and 2.0%).

Key Features:

- Broker-Accurate Lot Sizing: Uses SYMBOL\_TRADE\_TICK\_VALUE\_LOSS (with fallback to SYMBOL\_TRADE\_TICK\_VALUE), SYMBOL\_TRADE\_TICK\_SIZE, and SYMBOL\_VOLUME\_STEP / MIN / MAX normalization so position sizes remain accurate across 5-digit FX, 3-digit JPY pairs, Metals (XAUUSD/XAGUSD), Indices, and Crypto.

- Three Configurable Risk Tiers: Simultaneously displays lot sizes and exact currency risk amounts for three user-defined risk percentages (e.g., 0.5%, 1.0%, 2.0%) based on Account Equity or Balance.

- Volatility-Calibrated SL & TP: Automatically computes Stop-Loss and Take-Profit distances in points, price units, and Reward-to-Risk ratio from the live ATR(N) reading on the active chart symbol and timeframe.

- Non-Trading Read-Only Indicator: Zero DLL imports, zero network calls, and zero automated order execution—purely an analytical on-chart risk HUD.

- Compact On-Chart HUD: Lightweight object-based panel with configurable corner placement, colors, and clean deinitialization on removal.

Input Parameters:

- ATR Period & Applied Timeframe: Controls the volatility lookback window used for distance calculations.

- SL ATR Multiplier & TP ATR Multiplier: Scales the Stop-Loss and Take-Profit distances relative to current ATR.

- Risk Tier 1 / Tier 2 / Tier 3 (%): Percentage of account capital risked per trade if stopped out at the ATR Stop-Loss distance.

- Risk Basis (Equity / Balance): Selects whether lot sizing references live Account Equity or Balance.

- HUD Appearance & Corner: Adjusts panel corner anchor, offsets, font size, and color scheme.

How to Use:

Attach the indicator to any MetaTrader 5 chart (FX, XAUUSD, Indices, or Crypto). The HUD updates automatically on new ticks and bar transitions, showing current ATR value, suggested SL/TP distances in points, and exact normalized lot sizes for each risk tier.
