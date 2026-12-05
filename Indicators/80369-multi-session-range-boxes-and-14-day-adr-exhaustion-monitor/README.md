# Multi-Session Range Boxes and 14-Day ADR Exhaustion Monitor

- **Catégorie** : Indicators
- **Auteur** : [Meng Chang Chen](https://www.mql5.com/en/users/cmc233)
- **Publié** : 2026-12-02T02:26Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80369
- **Fichiers** : `ApexDesk_Session_ADR_Monitor.mq5`

> Zero-DLL intraday session box indicator (Asia, London, New York) with 14-day Average Daily Range exhaustion tracking and dynamic ADR Upper/Lower target lines.

## Description

[![Multi-Session Range Boxes and 14-Day ADR Exhaustion Monitor](https://c.mql5.com/18/563/cb_session_adr_live__1.png "Multi-Session Range Boxes and 14-Day ADR Exhaustion Monitor")](https://c.mql5.com/18/563/cb_session_adr_live.png "https://c.mql5.com/18/563/cb_session_adr_live.png")

Multi-Session Range Boxes and 14-Day ADR Exhaustion Monitor is a lightweight, zero-DLL MetaTrader 5 indicator that plots historical Asia, London, and New York trading session ranges directly from chart bars alongside a live Average Daily Range (ADR) exhaustion HUD.

Key Features:

- Direct Bar-Scanned Session Boxes: Computes Asia, London, and New York High/Low boxes directly from the active chart's OnCalculate bar arrays with zero secondary-timeframe lag or repainting.

- 14-Day Average Daily Range (ADR) Audit: Calculates ADR over completed daily bars, compares Today's Range against the historical average (% used), and displays remaining ADR capacity in points.

- Dynamic ADR Upper & Lower Target Lines: Automatically projects daily exhaustion levels (Today Low + ADR and Today High - ADR) directly onto the chart.

- Active Session Window Detector: Highlights Asia, London, New York, and London-New York Overlap windows using broker server time.

- High-DPI Auto-Scaling & Customizable Layout: Scales cleanly across 100%-200% Windows displays with 4-corner HUD anchoring and hollow/filled box options.

Inputs:

- InpAdrDays (default 14): Completed trading days used to calculate ADR.

- InpLookbackDays (default 5): Number of recent trading days to plot session boxes.

- InpAsiaStartHour / EndHour, InpLondonStart / End, InpNyStart / End: Configurable broker server-time session hours.

- InpAsiaColor / InpLondonColor / InpNyColor & InpFillBoxes: Visual styling for session boxes.

- InpShowAdrLines: Toggle Upper/Lower ADR dotted target lines.
