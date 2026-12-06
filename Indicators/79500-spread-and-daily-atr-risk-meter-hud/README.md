# Spread and Daily ATR Risk Meter HUD

- **Catégorie** : Indicators
- **Auteur** : [VAN THANH NGUYEN](https://www.mql5.com/en/users/thanhnvkc)
- **Publié** : 2026-11-14T04:29Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79500
- **Fichiers** : `SpreadATR_RiskMeter.mq5`

> Compact zero-buffer MetaTrader 5 on-chart HUD displaying live Spread in points and pips, Daily ATR(14) range consumption percentage, broker Stops/Freeze levels, and 1R lot size.

## Description

OVERVIEW

Spread and Daily ATR Risk Meter HUD is a lightweight, zero-buffer on-chart informational indicator for MetaTrader 5. It monitors real-time execution conditions and calculates a reference 1R position size directly from the chart without cluttering candles or adding subwindows.

KEY METRICS DISPLAYED

- Live Spread & Pip Conversion: Displays current symbol spread in both points and standard pips, highlighted against a customizable warning threshold (InpWarnSpreadPoints).

- Daily ATR(14) & Today Range Usage (%): Tracks completed Daily ATR points alongside how much of today's average daily range has already been consumed.

- Broker Execution Constraints: Reads live SYMBOL\_TRADE\_STOPS\_LEVEL and SYMBOL\_TRADE\_FREEZE\_LEVEL distances in points.

- 1R Reference Lot Size: Uses OrderCalcProfit() (with automatic tick-value fallback and SYMBOL\_VOLUME\_STEP normalization) to estimate a disciplined 1R position size for the configured account risk percentage and Daily ATR multiple.

INPUT PARAMETERS

- InpRiskPercent: Target account risk percentage per 1R trade (default: 1.0%).

- InpATRPeriod: Daily ATR calculation period (default: 14).

- InpStopATRMult: Reference stop-loss distance expressed as a multiple of Daily ATR (default: 0.50).

- InpWarnSpreadPoints: Spread threshold in points for elevated-spread visual alert (default: 30).

- InpPositionCorner: Chart corner anchor for the HUD card (CORNER\_LEFT\_UPPER by default).

- InpOffsetX / InpOffsetY: Horizontal and vertical pixel margins from the selected corner.

INSTALLATION

Copy SpreadATR\_RiskMeter.mq5 into your MetaTrader 5 MQL5/Indicators folder, compile in MetaEditor (0 errors, 0 warnings), and attach to any chart. This is a read-only informational HUD indicator and does not place or modify orders.

[![](https://c.mql5.com/18/561/01_SpreadATR_RiskMeter_EURUSD_1280x720__1.png)](https://c.mql5.com/18/561/01_SpreadATR_RiskMeter_EURUSD_1280x720.png "https://c.mql5.com/18/561/01_SpreadATR_RiskMeter_EURUSD_1280x720.png")[![](https://c.mql5.com/18/561/02_SpreadATR_RiskMeter_XAUUSD_Alert_1280x720__1.png)](https://c.mql5.com/18/561/02_SpreadATR_RiskMeter_XAUUSD_Alert_1280x720.png "https://c.mql5.com/18/561/02_SpreadATR_RiskMeter_XAUUSD_Alert_1280x720.png")

---

 

---
