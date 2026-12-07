# Alpha Beta Trend + Dashboard - AKM

- **Catégorie** : Indicators
- **Auteur** : [Amarnath Kondiyan Mohan](https://www.mql5.com/en/users/amarfx)
- **Publié** : 2026-07-14T08:13Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/74958
- **Fichiers** : `Alpha_Beta_Trend.mq5`

> Variable Configurations to TestScalper Setup: Try an $\alpha$ of 0.45 and a $\beta$ of 0.12. The dashboard cells will flash changes rapidly, reacting instantly to short-term pullbacks.Swing Configuration: Lower the values to an $\alpha$ of 0.15 and a $\beta$ of 0.02. The matrix cells will stabilize, ignoring intraday market noise and preserving a clear view of macroscopic trends.

## Description

[![](https://c.mql5.com/18/181/AlphaBeta__1.png)](https://c.mql5.com/18/181/AlphaBeta.png "https://c.mql5.com/18/181/AlphaBeta.png")

Alpha-Beta Trend Filter with Multi-Timeframe Matrix Dashboard

## 1. Overview

The **Alpha-Beta Trend Filter** is a predictive smoothing indicator derived from control theory and digital signal processing. Conceptually, it serves as a simplified, steady-state Kalman filter. While standard Moving Averages (SMA, EMA, LWMA) rely strictly on averaging past data—and thus inherently lag behind live price action—the Alpha-Beta filter actively estimates the current "true" price and the velocity of the trend while stripping out market noise.

This specific MQL5 implementation upgrades the classic single-line indicator by incorporating a **Multi-Symbol, Multi-Timeframe Matrix Dashboard**. It allows traders to monitor the Alpha-Beta trend bias across an entire portfolio directly from a single chart, updating dynamically on every tick.

## 2. The Mathematical Engine

The filter operates iteratively on each new price bar. It relies on two primary tuning coefficients:

* **$\alpha$ (Alpha):** The price sensitivity coefficient. It controls the weight given to the raw new price observation versus the filter's internal prediction.
* **$\beta$ (Beta):** The velocity sensitivity coefficient. It controls the responsiveness to changes in the trend's momentum.

The algorithm executes in two distinct phases per bar:

**Phase 1: The Prediction Step**

Before the current bar closes, the filter forecasts the current price ($\hat{P}\_{t}$) and velocity ($\hat{V}\_{t}$) based on the previous bar's calculated state:

$$\hat{P}\_{t}=P\_{t-1}+V\_{t-1}$$

$$\hat{V}\_{t}=V\_{t-1}$$

**Phase 2: The Update Step**

Once the actual closing price ($Z\_{t}$) prints, the filter calculates the error/residual ($E\_{t}$) between its prediction and reality, and updates its internal state:

$$E\_{t}=Z\_{t}-\hat{P}\_{t}$$

$$P\_{t}=\hat{P}\_{t}+\alpha E\_{t}$$

$$V\_{t}=\hat{V}\_{t}+\beta E\_{t}$$

*Where:*

* **$Z\_{t}$:** Actual closing price of the current bar.
* **$P\_{t}$:** Updated, smoothed price estimate (plotted on the chart).
* **$V\_{t}$:** Updated velocity (used to determine bullish/bearish trend bias).

## 3. Key Features of this Implementation

* **Zero-Lag Predictive Smoothing:** The main indicator line hugs price action much tighter than traditional EMAs, making it an excellent foundational layer for fast crossover strategies.
* **Dynamic Color-Coded Plotting:** The main chart line utilizes DRAW\_COLOR\_LINE to shift automatically between Blue (Bullish velocity) and Red (Bearish velocity) based on the internal state of $V\_{t}$.
* **Non-Intrusive Matrix Dashboard:** An on-chart graphical UI tracks the trend state (Bull, Bear, Wait) of up to 5 timeframes across a user-defined list of external symbols.
* **Lightweight Resource Management:** External symbols and timeframes in the dashboard do not load the full history. The script pulls only the minimum required bars via CopyClose() to calculate the live state, preventing terminal lag.

## 4. Input Parameters Explained

### Filter Engine Settings

* **inpAlpha (Default: $0.2$):** Range is typically $0.1$ to $0.9$. A higher $\alpha$ tracks the raw price closely (excellent for scalping); a lower $\alpha$ heavily smooths the line to ignore sideways chop (better for swing trading).
* **inpBeta (Default: $0.05$):** Range is typically $0.01$ to $0.5$. A higher $\beta$ reacts aggressively to sudden momentum shifts. A very low $\beta$ assumes a steady, unwavering trend.

### Dashboard Grid Settings

* **inpSymbols (Default: "EURUSD,GBPUSD,USDJPY,AUDUSD"):** A comma-separated string of the symbols you wish to track. The code parses this automatically using StringSplit() .
* **Timeframe Toggles ( showM5 through showD1 ):** Boolean inputs that allow you to customize which columns appear on your matrix dashboard.

## 5. Architecture & Code Highlights

For MQL5 developers reviewing the source code, note the following structural choices:

* **Time-Series Indexing:** MQL5 natively indexes arrays from oldest to newest. To align with standard trading logic (where [0] is the current live bar), the code aggressively utilizes ArraySetAsSeries(buffer, true) for all indicator buffers and fetched arrays.
* **State Extraction Helper:** The GetStateForTarget() function is a standalone loop used by the dashboard. It fetches 50 bars of close prices for the target symbol/timeframe, initializes the prediction engine, and returns an integer state ( 0 for Bull, 1 for Bear) without needing external iCustom calls.
* **Clean Object De-initialization:** The OnDeinit() function loops through the UI prefix ( AB\_Matrix\_ ) to ensure all graphical labels are wiped from the chart the moment the indicator is removed.

## 6. Trading Applications

* **Scalping Configuration:** Try an $\alpha$ of 0.45 and a $\beta$ of 0.12 . The color-coded line will flip rapidly, allowing you to catch micro-trends on the M1 or M5 charts.
* **Macro Swing Configuration:** Lower the values to an $\alpha$ of 0.15 and a $\beta$ of 0.02 . The indicator will flatten out during intraday noise, keeping you in the trade until a genuine macroscopic velocity shift occurs.
* **Matrix Confluence:** Use the dashboard to only take trades on your current chart when the H1, H4, and D1 cells for that specific symbol are completely aligned in the same color.
