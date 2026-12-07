# RiskLot ATR Calculator - Equity Lot Size and Spread Cost HUD

- **Catégorie** : Indicators
- **Auteur** : [Sathit Manichot](https://www.mql5.com/en/users/hook007)
- **Publié** : 2026-12-07T03:23Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80482
- **Fichiers** : `RiskLot_ATR_Calculator.mq5`

> RiskLot ATR Calculator is a lightweight, read-only on-chart HUD that computes exact broker-normalized lot sizes across three customizable equity-percentage risk tiers using live ATR-based or fixed-point Stop Loss.

## Description

![](https://c.mql5.com/18/563/risklot_atr_hud.png)

RiskLot ATR Calculator is a lightweight, read-only on-chart HUD that computes exact broker-normalized lot sizes across three customizable equity-percentage risk tiers (default 0.50%, 1.00%, and 2.00%) using either live ATR-based Stop Loss distance or a fixed SL in points.

**Key Features:**

* Asset-agnostic sizing: uses live SYMBOL\_TRADE\_TICK\_VALUE\_LOSS, SYMBOL\_TRADE\_TICK\_SIZE, and SYMBOL\_VOLUME\_STEP to work accurately on Gold (XAUUSD), Forex majors/crosses, Indices, Crypto, and Standard Cent accounts.
* Real-time Spread Audit: displays live spread in points, exact cost per 1.00 lot in account currency, and spread-to-SL percentage with automatic color warning when spread exceeds your threshold.
* Live Margin & Contract Info: displays estimated margin requirement for Tier 2, minimum broker lot, tick value, and contract size.
* Clean 4-corner positioning (CORNER\_LEFT\_UPPER / RIGHT\_UPPER / LEFT\_LOWER / RIGHT\_LOWER) with automatic chart cleanup on removal.

**Parameters:**

* InpRiskPct1 / 2 / 3: Three risk tiers (% of Equity or Balance).
* InpUseATR\_SL, InpATRPeriod, InpATRMult, InpFixedSLPts: Switch between ATR-based or fixed-point SL distance.
* InpWarnSpreadATRPct: Highlights spread in red if spread exceeds this % of SL distance.
