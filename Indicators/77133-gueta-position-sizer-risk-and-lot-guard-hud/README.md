# Gueta Position Sizer: Risk and Lot Guard HUD

- **Catégorie** : Indicators
- **Auteur** : [Mahdi Goodarzi](https://www.mql5.com/en/users/guetaquant)
- **Publié** : 2026-09-08T15:16Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/77133
- **Fichiers** : `Gueta_Position_Sizer_MT5-1_0.mq5`

> Real-time risk calculator and lot size guard HUD for MT5. Computes exact lot sizing based on account balance, target risk %, and dynamic ATR Stop Loss with minimum lot overshoot warning.

## Description

**Gueta Position Sizer** is a professional, lightweight on-chart risk calculator and minimum lot guard designed for MetaTrader 5. It dynamically computes the exact position size in lots based on your specified risk percentage and Stop Loss distance, helping traders enforce institutional risk management across Forex, Indices, and Commodities.

![Gueta Position Sizer: Risk and Lot Guard HUD](https://c.mql5.com/18/184/gueta_screenshot_750x394__4.jpg "Gueta Position Sizer: Risk and Lot Guard HUD")

### Core Mathematical Principle

The indicator solves the fundamental position sizing formula in real time:

Position Size (Lots) = (Account Balance × Risk %) / (SL Points × Tick Value / Tick Size)

All calculated lots are automatically normalized to the broker's exact LOT\_STEP , LOT\_MIN , and LOT\_MAX parameters.

### Key Features

* **Exact Risk Sizing:** Define risk from 0.1% to 5.0% of account balance or equity.
* **Dynamic Volatility (ATR) Mode:** Automatically adjust Stop Loss to market volatility using Average True Range.
* **Minimum Lot Guard:** Instantly warns the trader in bold red text if the minimum possible contract (e.g., 0.01 lot) exceeds the target risk budget.
* **Live Heads-Up Display (HUD):** Shows account balance, risk amount in currency, tick value, required margin, and recommended lot size directly on the chart.
* **Zero External Dependencies:** Self-contained MQL5 indicator without DLLs or third-party libraries.

### Indicator Parameters

| Parameter | Default Value | Description |
| --- | --- | --- |
| **InpRiskPercent** | 1.0 | Target risk as a percentage of account balance (e.g. 1.0 = 1%) |
| **InpStopLossPoints** | 300 | Fixed Stop Loss distance in points (used when ATR mode is false) |
| **InpUseATR** | true | Use Average True Range for dynamic volatility-based Stop Loss |
| **InpATRPeriod** | 14 | Period for ATR calculation |
| **InpATRMultiplier** | 1.5 | ATR multiplier for Stop Loss distance |
| **InpCorner** | CORNER\_LEFT\_UPPER | Chart corner to anchor the risk HUD panel |

### Interpretation & Alerts

The indicator updates on every incoming tick. When the HUD displays **NORMAL (GREEN)**, your position size respects your chosen risk limit. If the account capital is insufficient for the asset's minimum contract size, the HUD turns **ALERT (RED)** with the exact risk overshoot warning.
