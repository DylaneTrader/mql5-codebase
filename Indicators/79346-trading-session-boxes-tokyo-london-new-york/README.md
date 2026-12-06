# Trading Session Boxes: Tokyo, London, New York

- **Catégorie** : Indicators
- **Auteur** : [Dragos Mihai Ofrim](https://www.mql5.com/en/users/dragos27)
- **Publié** : 2026-11-09T12:52Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79346
- **Fichiers** : `SessionBoxes.mq5`

> Draws the Tokyo, London and New York sessions of the last few days as boxes from each session's high to its low, with the high and low printed on the chart. Session hours are set in server time.

## Description

![Trading Session Boxes: Tokyo, London, New York](https://c.mql5.com/18/561/mt5_codebase__2.png)

Each session becomes a rectangle from its start to its end time, spanning the highest high and lowest low traded inside it. Optional labels show the session name with its high above the box and the low below it (the New York labels sit inside its box, since New York overlaps London and often shares its high or low). The box of a session in progress grows as new highs or lows print.

Session hours are whole hours in **broker server time**, not your local time and not GMT. The defaults suit a GMT+2 / GMT+3 server that follows US daylight saving, which many brokers use:

| Session | Server hours | GMT in northern winter |
| --- | --- | --- |
| Tokyo | 02 to 11 | 00 to 09 |
| London | 10 to 19 | 08 to 17 |
| New York | 15 to 24 | 13 to 22 |

For another broker, look at the server time in Market Watch and shift the hours. A session can run past midnight: set an end hour lower than the start hour (for example 22 to 7).

Notes:

* Boxes are drawn on M1 to H1. On H4 and above the sessions do not line up with the bars, so nothing is drawn.
* Days with no bars (weekends, holidays) are skipped and do not count towards "Days to show".
* Boxes use only bars that have already traded, so past boxes never change. All objects are removed when the indicator is taken off the chart.
* On MT4 a filled box is drawn behind the candles; with "Fill boxes" off it is an outline.

### Inputs

| Input | Default | What it does |
| --- | --- | --- |
| Days to show | 5 | How many trading days of sessions to draw |
| Tokyo start hour / end hour | 2 / 11 | Server time hours (0-24) |
| London start hour / end hour | 10 / 19 | Server time hours (0-24) |
| New York start hour / end hour | 15 / 24 | Server time hours (0-24) |
| Tokyo, London, New York colour | dark blue, dark purple, dark green | Box colours |
| Fill boxes | true | Filled boxes or outlines |
| Show labels | true | Session name, high and low on the chart |
| Label colour | Dark gray | Label text colour |
| Label font size | 8 | Label text size |

The MT4 version has a "Note" text input at the top as a reminder that the hours are server time.
