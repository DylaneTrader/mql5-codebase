# Spread Session Recorder

- **Catégorie** : Experts
- **Auteur** : [BRAINGRAIN TECHNOLOGIES LLP](https://www.mql5.com/en/users/amul1)
- **Publié** : 2026-11-12T08:47Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79460
- **Fichiers** : `SpreadSessionRecorder.mq5`

> Records the spread of one or many symbols to CSV every minute (min, time-weighted average, max), with ready tables per hour of day and per trading session. Restart-safe, never trades.

## Description

Spread Session Recorder writes the spread of one or many symbols to CSV files from a single chart, and keeps ready-made tables per hour of the day and per trading session.

Suitable symbol and timeframe: any. It works on ticks, so the chart timeframe does not change the result. Attach it to one chart, for example EURUSD M1, and list the symbols you want in "Symbols".

What it records:

- Every tick is counted, not one snapshot per second. Each row (default 60 seconds) holds the number of ticks, the seconds covered by quotes, the minimum, the time-weighted average and the maximum spread in points, plus the last bid and ask.

- Several symbols from one chart: list them in "Symbols" (comma separated), leave it empty for the chart symbol, or type \* for every Market Watch symbol (up to 50).

- Each row carries a session label: ASIA, LONDON, LONDON\_NY, NEWYORK, ROLLOVER or OFF. Session hours are inputs in GMT; the server's GMT offset is detected or can be set.

- A summary file per symbol and month: one line per hour of the day (GMT) and per session, with rows, hours covered, ticks, minimum, time-weighted average, average of the row maximums, maximum and when that maximum happened.

![](https://c.mql5.com/18/561/screenshot-750x500__1.png)

Restart-safe:

- When it starts again (terminal restart, new chart, changed inputs) it reads its own CSV, rebuilds the tables, and fills the hours it missed from the terminal's tick history (up to "Backfill hours"). No duplicate rows and no lost rows.

- If a CSV is open in a program that locks it, rows wait in memory and are written when the file is free.

- Quotes older than "Stale seconds" are not counted, so a closed market does not pull the average down or up.

Files: MQL5\Files\SpreadRecorder\SYMBOL\_yyyymm.csv and SYMBOL\_yyyymm\_summary.csv (or the common folder if you choose it).

Row columns: time\_server, time\_gmt, symbol, session, ticks, covered\_s, min\_pts, avg\_pts, max\_pts, bid, ask

Summary columns: group, key, rows, hours\_covered, ticks, min\_pts, avg\_pts, avg\_row\_max\_pts, max\_pts, max\_at\_server

Uses: compare brokers or account types, find the hours when spread is wide before you trade or set a spread filter, check rollover widening, keep evidence of spread spikes.

How it was checked: a built-in self-test (30 checks, run with "Self test" = true in the Strategy Tester), a 5-day real-tick tester run on three symbols checked by an independent script, a per-minute comparison against raw ticks for one day (every minute matched), and a live demo chart run stopped and started again with no duplicate rows.

Inputs: Symbols, Row seconds, Backfill hours, Stale seconds, Folder, Common folder, Summary minutes, session hours (GMT), GMT offset, rollover window, panel position, font and colours.

The panel on the chart shows the current session and, per symbol (up to 20 lines), the spread now, the average for this hour of the day, for the current session and for the month, the month's maximum and the number of rows.

The EA does not open, close or modify any order or position.
