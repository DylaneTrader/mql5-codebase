# Donchian Channel Breakout and ATR Volatility Expert Advisor with Live HUD

- **Catégorie** : Experts
- **Auteur** : [Shahzaib Muhammad Munir](https://www.mql5.com/en/users/172472103)
- **Publié** : 2026-12-09T16:08Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80792
- **Fichiers** : `SQ_Donchian_ATR_Breakout_EA.mq5`

> Closed-bar Donchian Channel Breakout EA with EMA trend filter, ATR stop-loss/take-profit, OrderCalcProfit() dynamic % risk sizing, auto Break-Even, ATR trailing stop, daily loss guard, and DPI-aware HUD.

## Description

[![](https://c.mql5.com/18/564/SQ_Donchian_ATR_Chart_CodeBase__1.png)](https://c.mql5.com/18/564/SQ_Donchian_ATR_Chart_CodeBase.png "https://c.mql5.com/18/564/SQ_Donchian_ATR_Chart_CodeBase.png")

Donchian Channel Breakout and ATR Volatility Expert Advisor is a clean, transparent, open-source MetaTrader 5 trend-following EA built around classic closed-bar Donchian Channel breakouts, an optional EMA trend filter, ATR-based stop-loss and take-profit sizing, and full MQL5 broker safety checks.

Designed for educational study and customizable live/demo testing across Forex pairs, Metals, and Indices with zero DLLs and zero repainting.

Key Features:

- Closed-Bar Donchian Breakout Logic: Evaluates signals strictly once per completed candle against the prior N-bar Donchian High/Low channel (default 20 bars), preventing intrabar whipsaws.

- Optional Trend Filter & Shorter Exit Channel: Filters entries with a configurable EMA (default 200) and optionally closes open trades when price closes across a shorter opposite Donchian channel (default 10 bars).

- Native OrderCalcProfit() Position Sizing: Supports both Dynamic % Equity Risk (calculated accurately via native OrderCalcProfit() with an OrderCalcMargin() margin cap and stop-out shield) and Fixed Lot sizing.

- ATR Volatility SL/TP, Auto Break-Even & Trailing Stop: Automatically calculates initial Stop-Loss and optional Take-Profit from ATR multiples, then protects winning trades with configurable Break-Even and ATR Trailing Stop (respecting broker StopsLevel and FreezeLevel).

- Account & Execution Safeguards: Includes single-position enforcement per symbol/magic (no martingale, no grid), Daily Equity Loss Pause guard, Max Spread filter, optional Broker-Hour Session filter, automatic broker filling-mode detection, and order/volume limit checks.

- DPI-Aware Visual HUD: Displays live Donchian channel levels, trend bias, ATR value, open position count, daily drawdown, and spread cleanly on both standard Windows and HiDPI/Retina displays (automatically skipped during non-visual optimization for speed).

Main Input Parameters:

- Strategy Rules: InpDonchianPeriod, InpExitOnChannel, InpExitPeriod, InpUseTrendFilter, InpTrendEmaPeriod.

- Volatility & Management: InpAtrPeriod, InpAtrSlMult, InpAtrTpMult, InpUseBreakEven, InpBeTriggerAtr, InpBeOffsetPoints, InpUseAtrTrail, InpTrailAtrMult.

- Risk & Safety: InpLotMode (Risk % or Fixed), InpRiskPercent, InpFixedLot, InpMaxLotCap, InpMaxDailyLossPct, InpMaxSpreadPoints, InpUseSessionFilter, InpSessionStartHour, InpSessionEndHour.
