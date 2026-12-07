# Spread Monitor Panel - live spread with spike alerts

- **Catégorie** : Indicators
- **Auteur** : [Dror Munk](https://www.mql5.com/en/users/dmck)
- **Publié** : 2026-07-02T08:41Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/74565
- **Fichiers** : `SpreadMonitorPanel.mq5`

> On-chart panel with the live spread of the chart symbol - current, minimum, average and maximum since attach - color-coded against your warning and danger thresholds, plus an optional alert when the spread stays at the danger level for N consecutive seconds (news and rollover spikes).

## Description

Spread Monitor Panel is a lightweight on-chart panel that makes the real cost of trading visible: the live spread of the chart symbol, refreshed every second.

It shows the current spread in points (float-spread safe: computed from Ask-Bid, not the integer symbol property), plus the minimum, average and maximum since the indicator was attached, with the sample count and starting time. The current value is color-coded: green below your warning threshold, orange between warning and danger, red at or above danger.

An optional alert fires when the spread holds at or above the danger threshold for N consecutive seconds - the classic news-release / rollover spike pattern - with a configurable cooldown so it does not spam you.

Inputs: warning and danger thresholds in points, alert on/off, sustained seconds, alert cooldown, panel corner, X/Y offsets and font size.

![](https://c.mql5.com/18/181/SMP_screenshot.png)

Typical uses: deciding whether conditions are tradeable before news, comparing broker spreads on a demo vs live, tuning the max-spread filter of an EA, and documenting spread behaviour of a symbol across sessions.

Monitoring only: it places no trades, has no buffers and no plots, and works on any symbol and timeframe.
