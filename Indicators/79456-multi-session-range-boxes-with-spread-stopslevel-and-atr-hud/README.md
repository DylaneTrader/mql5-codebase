# Multi-Session Range Boxes with Spread, StopsLevel and ATR HUD

- **Catégorie** : Indicators
- **Auteur** : [Li Lu](https://www.mql5.com/en/users/makesomemoney)
- **Publié** : 2026-11-12T07:59Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79456
- **Fichiers** : `Session_Liquidity_Boxes_HUD.mq5`

> Draws non-repainting Tokyo/Asia, London, and New York intraday session high/low range boxes, exposes running session High/Low buffers for EAs via iCustom, and displays a live Spread, Broker StopsLevel, and ATR(14) points HUD.

## Description

### Overview

**Session\_Liquidity\_Boxes\_HUD** plots clean, non-repainting intraday range boxes for the Tokyo/Asia, London, and New York trading sessions directly on the price chart while exposing running session High and Low series via indicator buffers for Expert Advisor integration.

![Session_Liquidity_Boxes_HUD on USDJPY H1](https://c.mql5.com/18/561/Session_Liquidity_Boxes_USDJPY_H1__1.png "Session_Liquidity_Boxes_HUD on USDJPY H1")

### Key Features

* **Three Configurable Intraday Sessions**: Independent enable toggles, server-time start/end hours (supporting overnight wraparound), and custom fill colors for Asia, London, and New York sessions.
* **EA-Ready Indicator Buffers**: Buffer 0 ( Session High ) and Buffer 1 ( Session Low ) expose the active session boundaries to iCustom / CopyBuffer with explicit chronological indexing and EMPTY\_VALUE outside active hours.
* **Instance-Isolated Chart Objects**: Uses a unique per-instance object prefix so multiple indicator instances or other chart tools never collide on recalculation or removal.
* **Live Broker-Safety & Volatility HUD**: Displays current symbol SYMBOL\_SPREAD , SYMBOL\_TRADE\_STOPS\_LEVEL , and ATR(14) in points so discretionary traders and algo developers can verify stop-placement clearance at a glance.

### Input Parameters

* InpShowAsia / InpAsiaStartHour / InpAsiaEndHour — Toggle and server-time window for the Tokyo/Asia session (default 00:00–08:00 ).
* InpShowLondon / InpLondonStartHour / InpLondonEndHour — Toggle and server-time window for the London session (default 08:00–14:00 ).
* InpShowNY / InpNYStartHour / InpNYEndHour — Toggle and server-time window for the New York session (default 14:00–21:00 ).
* InpMaxDays — Historical lookback in calendar days (default 7 ) to keep chart rendering fast.
* InpATRPeriod / InpShowHUD — ATR period and toggle for the top-left Spread / StopsLevel / ATR readout.
