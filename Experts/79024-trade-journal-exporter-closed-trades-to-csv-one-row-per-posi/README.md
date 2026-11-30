# Trade Journal Exporter - closed trades to CSV, one row per position, with MFE/MAE, R multiple and session

- **Catégorie** : Experts
- **Auteur** : [Jefry Francisco Rodriguez Campos](https://www.mql5.com/en/users/jefryrodriguez)
- **Publié** : 2026-10-31T17:42Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79024
- **Fichiers** : `TradeJournalExporter.mq5`

> Exports your closed trade history to a CSV file with one row per position (not per deal), ready for Excel, Python or any journal. Each row has ticket, symbol, magic number, comment, side, volume, entry and exit time and price, duration, initial SL and TP when known, gross profit, commission, swap, net result and R multiple. It also calculates MFE and MAE (best and worst price reached while the trade was open, in points and in money) from the M1 bars between entry and exit, plus the entry session (Asia, London, New York) and weekday. Filter by magic number (lists and ranges) and symbol (wildcards), pick the period, the column separator (; or ,) and the decimal mark, and save to MQL5\Files or the common folder. Tested on hedging accounts and in the Strategy Tester (netting logic included; feedback welcome), where the file is written when the test ends. Read-only: it never opens, modifies or closes a trade. No DLLs, no web requests.

## Description

**What it does**

The terminal history lists deals: a position closed in two parts appears as three lines, and a netting reversal as one deal that closes one position and opens another. This tool rebuilds the positions from the deals and writes one CSV row per closed position.

![Trade Journal Exporter CSV output](https://c.mql5.com/18/560/TradeJournalExporter__1.png "Trade Journal Exporter CSV output")

|  |  |
| --- | --- |
| **Column** | **Meaning** |
| ticket | Position identifier. |
| symbol, magic, comment, side, volume | Taken from the opening deal. Volume is the total volume opened. |
| entry\_time, entry\_price | First entry (volume-weighted price if the position was scaled in). Broker server time. |
| exit\_time, exit\_price | Last exit time; volume-weighted exit price when closed in parts. |
| duration\_min, duration | Time in the market. |
| sl, tp | Initial stop loss and take profit from the opening order. Empty when none was set with the order (a stop added later by modification is not known). |
| gross\_profit, commission, swap, net\_profit | Summed over all deals of the position. Commission includes fees. |
| risk\_money, r\_multiple | Money lost if the initial SL was hit, and net result divided by it. Empty when there was no SL. |
| mfe\_points, mae\_points | Maximum favourable / adverse excursion in points, from the M1 bars between entry and exit. |
| mfe\_money, mae\_money | The same excursions in account currency for the traded volume. |
| m1\_bars | Number of M1 bars used. |
| session, weekday | Session and weekday of the entry. |
| close\_reason | SL, TP, Expert, manual, stop out, etc. |

**Why it is useful**

* A one-row-per-trade file is the starting point for any analysis outside MT5: distribution of R, average MFE and MAE per strategy, results by session or weekday, how much of the favourable move was captured.
* MFE and MAE help to review stop and target placement: how far trades went against you before winning, and how much profit was left on the table.
* The magic number column and filter let you separate several Expert Advisors that trade on the same account.

**Inputs**

* **Period**: all history, custom dates (From / To, the To day is included) or the last N days. The period applies to the exit time.
* **Magic numbers**: empty for all, or a list such as 1001,2000-2999. Use 0 for manual trades.
* **Symbols**: empty for all, or a list such as EURUSD,XAU\*,\*JPY.
* **File name**, **Save in** (this terminal MQL5\Files, or the common folder), **Column separator** (; or ,), **Decimal mark** (point or comma; decimal comma needs the ; separator), **UTF-8 signature** (helps Excel with accented comments).
* **Calculate MFE / MAE**: can be switched off for a faster export.
* **Server time = UTC + N hours**, and the UTC hours where the London and New York sessions start and end. Asia is every other hour. Defaults: London 07-12, New York 12-21 (UTC). Server DST changes are not tracked: adjust the offset if you need it exact.
* **Re-export every N minutes**: live charts only (0 = export once when the EA is attached).

**How to use it**

* *Live or demo chart:* attach the EA to any chart. It writes the file immediately and, if you set a repeat interval, refreshes it. Close the file in Excel before the next export or the terminal cannot overwrite it. The EA does not need AutoTrading.
* *Strategy Tester:* the tester runs one Expert Advisor at a time, so to export the result of your own EA add two lines to it: **#define TJE\_LIBRARY** and **#include "TradeJournalExporter.mq5"** (put both files in the same folder), then call this in OnDeinit: **TJE\_Config c; c.Defaults(); c.folder = TJE\_FOLDER\_COMMON; string path; TJE\_Export(c, path);** In the tester the folder MQL5\Files belongs to the test agent, so the common folder is easier to find. When the EA is run on its own in the tester it exports the (empty) history of that run.

**Notes and limits**

* MFE and MAE use the high and low of M1 bars, which are Bid prices. The entry bar and the exit bar are used in full, so an excursion can be overstated by at most the range of one M1 bar. It is an analysis estimate, not a tick-exact figure. If the terminal cannot provide M1 history back to the entry (for example a very long trade beyond the bar limit of the terminal) the excursion columns of that row stay empty.
* Positions that are still open are not exported. A netting reversal is written as two rows: the closed position and the new one when it closes; commission of the reversing deal is split by volume.
* The whole account history is read, so positions opened before the chosen period are complete. Rows are in the order the positions were closed.
* Monetary values are in the account currency and follow the broker contract specification (OrderCalcProfit).
* The account number, name and balance are never written.
* Not financial advice; it reports what already happened.
