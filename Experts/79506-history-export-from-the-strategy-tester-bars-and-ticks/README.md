# History Export from the Strategy Tester (Bars and Ticks)

- **Catégorie** : Experts
- **Auteur** : [Robit Napit](https://www.mql5.com/en/users/robitnapit)
- **Publié** : 2026-11-13T12:39Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79506
- **Fichiers** : `HistoryExportTester.mq5`

> Exports bars of any timeframe and, optionally, every tick from the Strategy Tester to CSV, without the chart's 100,000-bar limit. Reports gaps inside trading sessions. Places no orders.

## Description

Exports price history from the Strategy Tester to CSV files: closed bars of any timeframe and, optionally, every tick.

**Why from the tester?** On a chart, history is limited by the "Max bars in chart" setting (100,000 bars by default, about three months of M1 data). The tester has no such limit, so years of M1 bars, or the real ticks of a period, come out in one run.

![Tester journal and the first rows of the exported files](https://c.mql5.com/18/561/screenshot_export__1.png "Tester journal and the first rows of the exported files")

**How to use**

1. In the Strategy Tester, select HistoryExportTester, the symbol and the date range. The test timeframe does not matter: the exported timeframe is set by an input.
2. For bars only, any model works, and "1 minute OHLC" is the fastest. For ticks, use "Every tick based on real ticks"; other models export the tester's generated ticks.
3. Run the test. The files are written to Terminal\Common\Files (or to the tester agent's MQL5\Files folder when "Write to the common folder" is off).

**Files**

* *<symbol>\_<timeframe>\_bars.csv*: time, open, high, low, close, tick\_volume, real\_volume, spread. Only closed bars are written; the bar still forming when the test ends is skipped.
* *<symbol>\_ticks.csv*: time\_msc, time, bid, ask, last, volume, flags.

**Gap report.** At the end, the journal shows how many gaps longer than N bars fall inside the symbol's trading sessions, and lists the ten largest. Weekends and daily breaks are not gaps. Market holidays are reported, because the session schedule still lists them as trading time.

**Example** (XAUUSD on a demo account): 646,444 M1 bars from January 2025 to October 2026 in one run, with 39 gaps, all of them holidays (Good Friday, Christmas, New Year, early closes on US holidays). One week of real ticks was 3.6 million ticks, about 240 MB of CSV, so export ticks in short date ranges.

**Inputs**

* Bars to export: the timeframe (default M1).
* Also export every tick: default false.
* File name prefix: default is the symbol name.
* Write to the common folder: default true.
* Report gaps longer than this many bars: default 5.

The Expert Advisor only reads data and never places, modifies or closes an order.
