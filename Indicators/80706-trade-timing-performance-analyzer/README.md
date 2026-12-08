# Trade Timing Performance Analyzer

- **Catégorie** : Indicators
- **Auteur** : [Luke John Smith](https://www.mql5.com/en/users/market-)
- **Publié** : 2026-12-07T18:34Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80706
- **Fichiers** : `MQLXpert_Trade_Timing_Performance_Analyzer_v1_01.mq5`

> Analyses completed MT5 trades by hour and weekday, displaying win rate, net P/L, profit factor and a 7×24 performance heatmap.

## Description

### 

### Trade Timing Performance Analyzer

Trade Timing Performance Analyzer is an MT5 indicator that analyses completed trades from account history and shows when trading performance has historically been strongest or weakest.

Instead of analysing price, the indicator analyses your actual completed trades and groups their results by **hour of day and weekday**.

The main dashboard includes a 7 × 24 heatmap, allowing traders and EA developers to quickly identify patterns in their trading history.

![](https://c.mql5.com/18/563/01_Trade_Timing_Performance_Analyzer_Overview.png)

## Features

* 7 × 24 hourly and weekday performance heatmap
* Analyse trades by entry time or closing time
* Win rate
* Net profit/loss
* Profit factor
* Average trade result
* Best and worst trading hour
* Best and worst weekday
* Filter by current symbol
* Filter by custom symbol
* Filter by Magic Number
* Analyse all history
* Analyse the last specified number of days
* Custom date range
* Minimum trade requirement for best/worst rankings
* CSV export
* Manual refresh button
* Includes commission, swap and fees in net trade results

## Heatmap

Each cell represents the combined net result of trades associated with a particular weekday and hour.

Green cells represent positive historical net results.

Red cells represent negative historical net results.

Grey cells indicate that no completed trades were found for that period.

This makes it possible to visually identify periods where a trading strategy or trading account has historically performed differently.

### 

## Entry Time and Close Time Analysis

The indicator can group trades using either:

**Entry Time**

Trades are assigned to the hour and weekday when the position was originally opened.

**Close Time**

Trades are assigned to the hour and weekday when the position was closed.

Switching between these modes can help distinguish between favourable entry periods and favourable exit periods.

![](https://c.mql5.com/18/563/02_Trade_Timing_Performance_Analyzer_Filtered_Close_Time.png)

## Filters

The analyser can process:

* All symbols
* Current chart symbol
* A custom symbol
* All Magic Numbers
* A specific Magic Number

This allows individual Expert Advisors, symbols or trading systems to be analysed independently.

### 

## CSV Export

Pressing **EXPORT CSV** creates a CSV report containing:

* Hourly statistics
* Weekday statistics
* Win rates
* Net results
* Profit factors
* Average trade results
* Complete heatmap data

The CSV file is saved in the MetaTrader 5 MQL5\Files directory.

![](https://c.mql5.com/18/563/03_Trade_Timing_Performance_Analyzer_CSV_Export.png)

## History Processing

The indicator reconstructs completed positions from MT5 deal history using the position identifier.

For example:

```
ulong positionID = (ulong)HistoryDealGetInteger(ticket,DEAL_POSITION_ID);
long entryType    = HistoryDealGetInteger(ticket,DEAL_ENTRY);

double net = HistoryDealGetDouble(ticket,DEAL_PROFIT)
           + HistoryDealGetDouble(ticket,DEAL_COMMISSION)
           + HistoryDealGetDouble(ticket,DEAL_SWAP)
           + HistoryDealGetDouble(ticket,DEAL_FEE);
```

This allows the analyser to calculate net historical results rather than using gross profit alone.

### 

## Important

The displayed statistics describe historical account activity only.

They do not predict future trading performance.

Times are based on the timestamps stored in MetaTrader 5 account history and therefore normally correspond to the broker's server time.

**Developed by MQLXpert**  
**Code for Traders. By Traders.**
