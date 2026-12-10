# Session High/Low boxes with a live spread meter

- **Catégorie** : Indicators
- **Auteur** : [Dhashan Naidoo](https://www.mql5.com/en/users/dhashan)
- **Publié** : 2026-12-10T09:57Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80589
- **Fichiers** : `SessionSpreadMeter.mq5`

> A chart tool for session traders. It draws the Asia, London and New York ranges for the last N days, with each session high and low extended to the right edge, and shows the live spread against a limit you choose. The boxes rebuild each day and today's box grows while the session runs. Session times are server time and can be changed in the inputs; 24:00 is accepted. Inputs: start/end times, days to draw (1-20), colours, fill, labels, spread limit in points and label position. Note: history comes from M1 bars, so a session is drawn only if the terminal has M1 data for that day. No buffers and no DLLs, only chart objects, removed when the indicator is deleted. Compiled with 0 errors and 0 warnings.

## Description

![Session boxes and live spread meter](https://c.mql5.com/18/563/screenshot__1.png "Session boxes and live spread meter")A small chart tool for anyone who trades sessions or filters trades by spread.

What it draws

- A box for each session: Asia, London and New York.

- The high and low of each session as dotted lines that extend to the right edge of the chart.

- The session name and high as a label above each box.

- The boxes are rebuilt for the last `N` days and today's box grows while the session is open.

Spread meter

A label in the corner shows the current spread in points:

`Spread 18 pts (max 30)`

It turns green while the spread is inside your limit and red when it exceeds it, so you can see at a glance whether the market is tradeable.

Inputs

| Input | Meaning |

|---|---|

| Asia / London / New York start and end | `HH:MM` in server time; `24:00` is accepted |

| Days to draw | 1 to 20, default 3 |

| Show labels | Session names on the chart |

| Show spread / max spread | Spread meter and its limit in points |

| Colours, fill, font size, label position | Appearance |

Notes

- Times are server time (the broker's clock). If your broker is on a different offset, shift the strings — for example London 07:00–11:00 instead of 08:00–12:00.

- History comes from M1 bars, so a session is only drawn if the terminal has M1 data for that day. Download the symbol history first on a fresh installation.

- The indicator uses no buffers and no DLLs; it only creates chart objects, and removes them when it is deleted.

Tested

Compiled on MetaEditor 5 with 0 errors and 0 warnings.
