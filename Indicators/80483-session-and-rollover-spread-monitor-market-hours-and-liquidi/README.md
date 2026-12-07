# Session and Rollover Spread Monitor - Market Hours and Liquidity Guard

- **Catégorie** : Indicators
- **Auteur** : [Sathit Manichot](https://www.mql5.com/en/users/hook007)
- **Publié** : 2026-12-07T03:23Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80483
- **Fichiers** : `Session_Rollover_Spread_Monitor.mq5`

> Session & Rollover Spread Monitor is a clean on-chart utility displaying active Tokyo, London, and New York trading sessions alongside a configurable Daily Rollover caution window and real-time spread analytics.

## Description

![](https://c.mql5.com/18/563/session_rollover_hud.png)

Session & Rollover Spread Monitor is a clean on-chart utility displaying active Tokyo (Asia), London, and New York trading sessions (including the London-New York liquidity overlap) alongside a configurable Daily Rollover caution window and real-time spread analytics.

**Key Features:**

* Automatic UTC & Broker Clock: enter your broker's GMT offset once to display synchronized UTC and broker time.
* Daily Rollover Guard: visually flags the thin-liquidity daily rollover period (default 20:45-22:15 UTC) when spreads typically widen sharply on Gold and FX.
* Live Daily Spread Statistics: tracks current spread, daily minimum, rolling tick average, and peak spread (resets automatically at UTC midnight), highlighting high-spread spikes above your threshold.
* Zero-lag timer refresh (1s) and clean object removal on deinit.

**Parameters:**

* InpBrokerUTCOffset: Broker server GMT offset in hours (e.g. 0 for UTC+0, +2/+3 for EET).
* InpRolloverStartHour/Min & InpRolloverEndHour/Min: Custom daily rollover warning window in UTC.
* InpSpreadWarnPts: Spread alert threshold in points.
