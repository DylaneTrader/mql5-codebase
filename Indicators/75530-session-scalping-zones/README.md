# Session Scalping Zones

- **Catégorie** : Indicators
- **Auteur** : [Phan Van Khoa](https://www.mql5.com/en/users/khoaphan0511)
- **Publié** : 2026-07-31T13:47Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/75530
- **Fichiers** : `session_scalper.mq5`

> Session-Based Scalping Indicator for MetaTrader 5. It automatically marks the Asian session high and low, then generates scalping signals at the London open when price breaks or retests those levels. The indicator draws dynamic session ranges, sends alerts and push notifications, and includes optional trend, volume and time filters. Works on M1, M5 and M15 charts for any symbol.

## Description

The indicator automatically calculates the Asian session (00:00-08:00 server time) high and low and visualizes them as horizontal levels on the chart. During the London session it monitors price action around these levels and produces buy/sell signals on confirmed breaks and retests.

The indicator is intended for manual scalping of the London open. It draws the current session range, highlights breakouts and retests, and does not repaint signals on closed bars.

**Input parameters:**

* **SessionStartHour** / **SessionEndHour** - customize the Asian session hours (default 00:00-08:00 server time);
* **UseTrendFilter** - require EMA trend confirmation before signals;
* **UseVolumeFilter** - skip low-volume moves;
* **SignalMode** - alerts, push notifications or arrows only;
* **StopLevelPips** / **TakeLevelPips** - trade management defaults.

![Session Scalping Zones](https://c.mql5.com/18/181/session_scalper_shot__1.png "Session Scalping Zones")

The indicator repaints nothing on closed bars and works on any symbol with M1, M5 or M15 timeframe.
