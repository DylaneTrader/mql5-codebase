# Tick-Only Spread Telemetry, Swap Decoder and 1-Lot Execution Cost Audit

- **Catégorie** : Indicators
- **Auteur** : [Meng Chang Chen](https://www.mql5.com/en/users/cmc233)
- **Publié** : 2026-12-02T02:31Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80370
- **Fichiers** : `ApexDesk_Spread_Swap_Audit.mq5`

> Zero-DLL on-chart execution monitor tracking genuine tick-only Min/Avg/Max spread, Spread-to-ATR ratio, decoded broker swap modes, 3x rollover day, and 1.0-lot all-in cost.

## Description

[![Tick-Only Spread Telemetry, Swap Decoder and 1-Lot Execution Cost Audit](https://c.mql5.com/18/563/cb_spread_audit_live__1.png "Tick-Only Spread Telemetry, Swap Decoder and 1-Lot Execution Cost Audit")](https://c.mql5.com/18/563/cb_spread_audit_live.png "https://c.mql5.com/18/563/cb_spread_audit_live.png")

Tick-Only Spread Telemetry, Swap Decoder and 1-Lot Execution Cost Audit is a lightweight, zero-DLL MetaTrader 5 utility indicator designed to measure real broker execution friction directly on the chart.

Key Features:

- Zero-Pollution Tick-Only Spread Sampling: Records Daily Minimum, Running Average, and Maximum spread strictly inside OnCalculate on genuine incoming ticks (resetting cleanly at daily server rollover) so idle timers never distort your daily average.

- Spread-to-ATR(N) Friction Ratio: Displays live spread in points and as a percentage of ATR(14) with automatic color warning when execution friction spikes.

- True All-In 1.0-Lot Cost & Margin: Converts live spread into account-currency monetary cost per 1.0 lot, adds optional round-turn ECN commission, and computes required 1.0-lot margin using OrderCalcMargin with clean contract/leverage fallback.

- Automatic Broker Swap Mode Decoder: Decodes all MetaTrader 5 ENUM\_SYMBOL\_SWAP\_MODE formats (Points, Base Currency, Margin Currency, Deposit Currency, Annual Interest %) and highlights the Triple-Swap rollover day automatically.

- Contract Audit: Displays Stops Level and Freeze Level in points on a High-DPI scaled HUD.

Inputs:

- InpCommissionPerLot (default 0.0): Optional round-turn ECN commission per 1.0 lot in account currency.

- InpAtrPeriod (default 14): ATR period for Spread-to-ATR% ratio.

- InpCorner / InpOffsetX / InpOffsetY: 4-corner HUD placement.
