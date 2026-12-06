# Spread By Hour - average and max spread per hour, live spread vs usual

- **Catégorie** : Indicators
- **Auteur** : [Saad Ferdi](https://www.mql5.com/en/users/saadbig02)
- **Publié** : 2026-11-18T14:55Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79763
- **Fichiers** : `Spread_By_Hour.mq5`

> Average and maximum spread for each server hour from bar history, live spread vs the usual spread of this hour, and the spread cost of 1 lot.

## Description

**Spread By Hour** shows the **average and maximum spread for each hour of the day** (broker server time), calculated from the symbol's own bar history, as a compact panel on the chart. Below the table it compares the **current spread** with the usual spread of the current hour and shows the **spread cost of 1 lot** in the account currency.

It answers a simple question that matters for every intraday strategy: at which hours is trading on this symbol cheap, and at which hours does the spread blow up at my broker? On the screenshot (gold, 20 days of M5 bars) the spread is about 5-6 points most of the day, but around the daily rollover hour it averages 15 points with spikes to 50.

### How it works

* Reads the bars of the last *InpDays* days on the timeframe *InpTF* (M5 by default) with CopyRates and groups the bar spread by server hour (0-23).
* Each hour gets a bar coloured from green (cheapest hours) to red (most expensive), with the average and maximum spread in points. Hours without data (market closed) are shown as "no data".
* The current hour is marked with ">". The live line turns red when the current spread is more than 1.5 times the usual spread of this hour.
* Cost of 1 lot = spread in points converted with the symbol's tick value and tick size, in the account currency.
* The table is recalculated every 10 minutes; the live line updates on every tick. If the history is not loaded yet, it retries every second.
* Optional CSV export of the table to MQL5\Files\SpreadByHour\_<symbol>.csv.

### Example

Gold (XAUUSD), M15 chart, 20 days of M5 bars:

[![](https://c.mql5.com/18/561/spread_by_hour_xauusd_m15__1.png)](https://c.mql5.com/18/561/spread_by_hour_xauusd_m15.png "https://c.mql5.com/18/561/spread_by_hour_xauusd_m15.png")

### Inputs

* **InpDays** (20) - days of history to analyse.
* **InpTF** (M5) - timeframe of the bars used for the statistics (H1 or lower; M1 gives the most detail).
* **InpSkipZero** (true) - ignore bars with spread 0 (no data).
* **InpExportCSV** (false) - write the table to a CSV file.
* **InpX / InpY / InpBarWidth** - position and size of the panel.
* **InpLowColor / InpHighColor / InpTextColor / InpBgColor** - colours.

### Notes

* MetaTrader stores one spread value per bar, and many brokers store the lowest spread of the bar. Treat the averages as a floor: the spread you actually pay at a given moment can be higher, which is why the live line is shown next to the history.
* Hours are broker server time, so they shift when the broker changes daylight saving time.
* The indicator only draws chart objects (prefix SPRH\_), has no buffers, and removes its objects when deleted.
