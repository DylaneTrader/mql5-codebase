# Asia Session Range and Liquidity Sweep Zones (BSL/SSL) with Live HUD

- **Catégorie** : Indicators
- **Auteur** : [Shahzaib Muhammad Munir](https://www.mql5.com/en/users/172472103)
- **Publié** : 2026-12-04T17:37Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80391
- **Fichiers** : `SQ_Asia_Session_Sweep_Zones.mq5`

> Plots daily Asia Session High/Low range boxes, extends session liquidity levels through London and New York sessions, and marks non-repainting closed-bar liquidity sweeps (BSL/SSL) with a live HUD.

## Description

![](https://c.mql5.com/18/563/SQ_Asia_Chart_CodeBase__1.png)  
Idea & Interpretation:

SQ Asia Session Sweep Zones is a MetaTrader 5 indicator designed for intraday liquidity-based traders (especially on XAUUSD / Gold and major Forex pairs on M5–M15 timeframes).

During the Asian session, price typically forms a consolidation range. Institutional order flow frequently sweeps above the Asia High (Buy-Side Liquidity / BSL) or below the Asia Low (Sell-Side Liquidity / SSL) during the London and New York sessions before expanding or reversing. This indicator automatically plots each day's shaded Asia session box, extends the High and Low levels across the trading day, and plots non-repainting closed-bar sweep arrows using two standard indicator buffers (compatible with iCustom() for Expert Advisors).

Indicator Buffers:

- Buffer 0 (Red Down Arrow): Asia High Sweep (BSL) confirmed on bar close.

- Buffer 1 (Green Up Arrow): Asia Low Sweep (SSL) confirmed on bar close.

Recommended Usage:

- Symbols: XAUUSD (Gold), EURUSD, GBPUSD, USDJPY

- Timeframes: M5, M15 (works on M1–H1)

Input Parameters:

- InpAsiaStartHour (default 0): Asia session start hour in broker server time (0–23).

- InpAsiaEndHour (default 7): Asia session end hour inclusive (0–23).

- InpExtendEndHour (default 20): Hour until which Asia High/Low levels extend and sweeps are tracked.

- InpDaysToDraw (default 15): Number of recent days to display range boxes and level lines.

- InpSweepBufferPips (default 5.0): Minimum pips beyond Asia High/Low required to confirm a liquidity sweep.

- InpFirstSweepOnly (default true): When true, marks only the first sweep per side per day.

- InpArrowOffsetPips (default 8.0): Vertical arrow offset distance from candle High/Low in pips.

- InpBoxColor / InpHighLineColor / InpLowLineColor: Customizable colors for the Asia box and extension lines.

- InpShowDashboard / InpHudTextColor: Toggle and text color for the live top-left HUD (Asia High/Low, Range in pips, Live Spread in pips, and Sweep Status).

- InpObjPrefix (default "SQ\_ASIA\_"): Unique prefix ensuring clean object removal without touching manual drawings.

- InpEnablePopupAlert / InpEnablePushAlert (default false): Optional live MT5 popup and mobile push notifications on confirmed sweeps.
