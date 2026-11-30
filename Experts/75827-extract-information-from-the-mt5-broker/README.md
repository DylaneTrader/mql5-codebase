# Extract information from the MT5 broker

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2026-09-07T14:50Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/75827
- **Fichiers** : `infobroker.mq5`

> This MT5 EA is a diagnostic tool that does not execute trades, but collects and displays technical specifications relating to the broker and the trading environment. The code is structured into four main blocks: Data Collection (CollectAll): Retrieves information on the account (leverage, currency), the symbol (digits, spread, swap, volumes, stop levels), latency (ping) and time zone (Server-UTC difference). Calculates the swap in real currency. Sampling (OnTick): Updates spread statistics (minimum, average, maximum) in real time. Output: Prints the data to the Experts log, saves it to a CSV file and displays it on a graphical panel on the chart (UpdatePanel). Helper: Functions such as CalcSwapInCurrency and various *ToStr functions convert the brokers raw numerical data into readable strings.

## Description

This Expert Advisor is **purely** a **diagnostic tool**: it does not open any trades, but analyses and ‘captures a snapshot’ of the environment in which MetaTrader 5 is running.

Once launched on the chart, it collects all the broker’s technical specifications and displays them in three ways:

1. **The chart panel** at the top left of the chart (with data updated in real time).
2. **Terminal log (the** ‘Experts’ tab at the bottom).
3. **CSV file** (saved in the MQL5/Files folder on your PC).

### What information does it extract?

The EA reads dozens of vital parameters in real time, grouping them by category:

* **Time Zone (Crucial):** Calculates the broker’s server time, your PC’s time and the exact difference between the server time and UTC (Greenwich) time.
* **Trading Costs:** Extracts the swap calculation method, the long and short swap values in real currency (per 1 lot), and the current spread.
* **Symbol Rules:** Digits (decimals), contract size, minimum/maximum/step volume, Stop Levels (minimum distance for placing Stop Loss and Take Profit orders) and Freeze Level.
* **Execution and Connection:** Ping in milliseconds (latency), connection status, order filling modes accepted by the broker (FOK, IOC) and margin calculation method.
* **Account:** Broker name, server, account currency, leverage and equity.

![](https://c.mql5.com/18/182/Screenshot_2026-08-07_191918__1.png)

![](https://c.mql5.com/18/182/Screenshot_2026-08-07_190946.png)
