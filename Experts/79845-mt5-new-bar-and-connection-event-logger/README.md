# MT5 New-Bar and Connection Event Logger

- **Catégorie** : Experts
- **Auteur** : [Savia Forex Software Solutions](https://www.mql5.com/en/users/tumelothudi)
- **Publié** : 2026-11-21T05:34Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79845
- **Fichiers** : `NewBarConnectionEventLogger.mq5`

> A lightweight MetaTrader 5 Expert Advisor that records new-bar events and terminal connection-state changes to a local CSV file. Designed for developers and traders who need reliable event logging, diagnostics and monitoring without executing trades.

## Description

## Overview

The MT5 New-Bar & Connection Event Logger is a lightweight diagnostic Expert Advisor developed by **Savia Forex Software Solutions**. It monitors newly observed chart bars and MetaTrader 5 terminal connection states, recording detected events in a local CSV file for subsequent inspection and analysis. The utility is intended for traders, MQL5 developers and system administrators who need greater visibility into trading-terminal activity, particularly when developing automated strategies, monitoring systems and signal-processing integrations. It does not open, modify or close trading positions.

## Key Features

* **New-Bar Detection:** Identifies newly observed bars on the monitored chart.
* **Connection Monitoring:** Records observed terminal connectivity states and detected changes.
* **CSV Event Logging:** Stores event records for review using Excel, other spreadsheet applications or custom analysis tools.
* **Duplicate Prevention:** Avoids repeatedly recording the same observed bar during normal processing.
* **Lightweight Operation:** Designed as a diagnostic utility without trading execution.
* **Development Support:** Provides useful event information for testing Expert Advisors, indicators and automated monitoring workflows.

## How It Works

When the Expert Advisor starts, it initializes its monitoring functionality and records the initial observed state.

During operation, it monitors chart activity and identifies newly observed bars. Relevant events are written to a CSV file, providing a chronological record that can assist with debugging and operational analysis.

The connection-monitoring component also tracks terminal connectivity information, allowing developers to investigate observed connection-state changes and related system behaviour.

The logger records events observed while it is operating. It does not reconstruct a complete historical record of events that occurred before activation or while the application was unavailable.

## Installation and Usage

1. Download the attached MQL5 source file.
2. Open the file in MetaEditor 5.
3. Compile the Expert Advisor.
4. Open MetaTrader 5 and select the chart you wish to monitor.
5. Attach the New-Bar & Connection Event Logger to the chart.
6. Review any available settings under the Inputs tab.
7. Allow the utility to run while market data is being received.
8. Locate the generated CSV file and inspect the recorded events.

The tool is suitable for observing activity on different symbols and timeframes. The accompanying demonstration was performed using **BTCUSD on the M1 timeframe**.

![Event Logger About](https://c.mql5.com/18/562/Screenshot_-_Event_Logger_About.png "Event Logger About")

![Event Logger](https://c.mql5.com/18/562/Screenshot_-_Event_Logger__1.png "Event Logger")

## Understanding the CSV Output

The generated CSV file provides a record of the events detected by the Expert Advisor.

New-bar records help identify when the logger observed the appearance of a new chart bar. Connection-related records provide information about the observed terminal connection state.

These records may be useful for:

* Investigating missing or delayed signal events.
* Comparing chart-bar activity with external automation logs.
* Diagnosing interruptions in MT5-connected workflows.
* Reviewing the behaviour of event-driven trading infrastructure.
* Supporting development and testing of automated trading systems.

The CSV is a diagnostic record, not a transaction history or proof of successful order execution.

![Event Logger CSV Results](https://c.mql5.com/18/562/MT5_Logger_CSV_Results__1.png "Event Logger CSV Results")

## Testing and Validation

The utility was tested in a MetaTrader 5 demo environment.

During testing, the logger successfully recorded the initial connection and bar events, followed by **seven consecutive BTCUSD M1 new-bar events without duplicate bar records** in the observed sequence.

No trading orders were placed.

Connection-recovery handling was also tested through simulation. A forced live network-disconnection test was not performed.

These results describe the completed test scenarios and do not guarantee identical behaviour under every network or terminal condition.

## Important Notes

* The Expert Advisor is intended for diagnostic and educational use.
* It does not generate trading recommendations or execute transactions.
* Event detection depends on the terminal's operation and the data available to the program.
* The generated CSV should be reviewed when investigating missing or unexpected activity.
* This utility does not replace comprehensive monitoring, alerting or recovery infrastructure.

## 

## Developer

**Savia Forex Software Solutions**

This utility is provided as a free, standalone MQL5 CodeBase contribution for educational, diagnostic and development purposes.
