# News Day Blocker - no new trades on US CPI and FOMC days

- **Catégorie** : Experts
- **Auteur** : [Augusto Martin D'anna](https://www.mql5.com/en/users/augustodanna)
- **Publié** : 2026-11-17T00:50Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79683
- **Fichiers** : `NewsDayBlocker.mq5`, `NyTime.mqh`

> Blocks new trades on US CPI and FOMC days (New York date). Built-in calendar 2015-2027, works in the Strategy Tester. Never opens trades.

## Description

![](https://c.mql5.com/18/561/cb_newsday.png)News Day Blocker stops new trades on US inflation (CPI) release days and Federal Reserve decision (FOMC) days. Days are counted by the New York date and the 2015-2027 calendar is built in, so it behaves the same live and in the Strategy Tester. It never opens trades.

### What it does on a news day

* Closes any position opened that day, manual or from any EA (optional magic number filter).
* Deletes pending orders (optional).
* Closes positions still open at a New York time you choose, for example 08:25 before the 08:30 CPI release (optional).
* Sets the terminal global variable NEWS\_DAY\_BLOCK to 1 (0 on other days), so your own EAs can read it: if(GlobalVariableGet("NEWS\_DAY\_BLOCK") == 1) return;
* Shows the New York time, today's status and the next CPI/FOMC date on the chart.

### Files

* NewsDayBlocker.mq5 - the utility (Experts folder)
* NyTime.mqh - server time to New York time with US and EU daylight saving, in the same folder

### Inputs

* Broker server clock: New York + 7, Central Europe, Eastern Europe, UTC or automatic (live only)
* Close positions opened on a news day, delete pending orders, close open positions at a New York time (-1 = off)
* Magic numbers to watch (empty = all, 0 = manual), status on the chart

### Notes

* Sources: bls.gov and federalreserve.gov. The calendar ends in December 2027; a warning is printed 60 days before. Release dates can change.
* Tested in the Strategy Tester, September to November 2026: a test position opened every day was closed only on the five CPI/FOMC days.
