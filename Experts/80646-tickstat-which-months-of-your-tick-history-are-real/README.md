# TickStat - which months of your tick history are real

- **Catégorie** : Experts
- **Auteur** : [Volodymyr Bobal](https://www.mql5.com/en/users/cresceent)
- **Publié** : 2026-12-07T17:16Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80646
- **Fichiers** : `TickStat.mq5`

> Shows which months of the "real ticks" tester history are recorded ticks and which are built from M1 bars. Does not trade.

## Description

The "Every tick based on real ticks" model replays recorded ticks only where the server has them. For older months the tester builds ticks from M1 bars, and nothing in the report tells you which is which. TickStat shows it.

Recorded ticks have a spread that moves inside the minute. Ticks built from an M1 bar all carry the one spread stored in the bar. TickStat counts, for every month, the share of minutes whose spread stayed the same from the first tick to the last, and prints one line per month in the tester journal:

2025-03 minutes 28948 ticks/min 58.0 mean spread 14.6 constant-spread minutes 100.0% GENERATED   
2026-03 minutes 30060 ticks/min 525.0 mean spread 16.8 constant-spread minutes 0.0% recorded

How to use:

* Run it in the strategy tester on M1, model "Every tick based on real ticks", over your whole test window.
* Read the journal. GENERATED (above 90%) means bar-built ticks, "mixed" means partly recorded, "recorded" means real tick data.
* Judge scalpers and EAs with tight stops only on the recorded months.

What I found on XAUUSD, MetaQuotes-Demo, Sep 2024 - Sep 2026: 100% constant-spread minutes up to April 2025, 85% in May 2025, 36-47% in June-August 2025, under 11% from September 2025. Ticks per minute rose from 57-83 to 370-640 in December 2025. The picture shows the monthly share.![Share of constant-spread minutes by month, XAUUSD](https://c.mql5.com/18/563/TickStat.png "Share of constant-spread minutes by month, XAUUSD")

Inputs:

* InpWriteCsv: also write one line per minute (ticks, mean/min/max spread) to Common\Files\tickstat\_<symbol>.csv.
* InpMinTicks: minutes with fewer ticks are skipped (default 3), so quiet minutes with one tick do not count as constant.

The EA opens no positions.
