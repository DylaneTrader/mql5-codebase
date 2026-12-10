# Level Radar

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-12-10T16:24Z
- **Mis à jour** : 2026-12-10T16:59Z
- **Source** : https://www.mql5.com/en/code/80839
- **Fichiers** : `LevelRadar.mq5`

> Intraday session levels and estimated touch probabilities before the session ends, for M1H1 charts.

## Description

**Level Radar** plots intraday session levels on the main MetaTrader 5 chart. Its dashboard ranks levels by the estimated probability that price will touch them before the session ends. It also shows the time remaining and historical forecast statistics. A check mark identifies a level already touched during the current session.

![Level Radar on EURUSD M30](https://c.mql5.com/18/564/LevelRadar__1.png "Level Radar on EURUSD M30")

Level Radar on EURUSD M30

The indicator tracks the previous session’s high, low and close (PDH, PDL and PDC), the overnight high and low (ONH and ONL), the session open (OPEN), the opening range (ORH and ORL), and the current session’s high and low (HOD and LOD). Opening-range levels appear once the opening range is complete.

**How touch probabilities are estimated**

A reading of **65% next to PDH** means the model estimates a 65% chance that price will reach the previous session’s high at some point before the current session ends. A touch can happen within a bar. The forecast concerns whether price reaches the level during the remaining session, regardless of where the bar or session closes. One session can touch several levels, so the percentages are separate estimates and do not have to add up to 100%.

1. **Measure the distance.** The model compares each level with the latest price on the chart. It scales that distance using the average range of up to ten completed sessions and an estimate of how much movement remains in the current session.
2. **Estimate the movement left in the session.** Full-day mode uses a historical profile of price movement in 30-minute intervals when that profile is available. Broker and custom sessions use the time remaining and adjust for how wide the current session’s range has been so far.
3. **Estimate how often that distance can be covered.** From up to twenty recent completed sessions, the indicator measures how far price moved above and below historical bar closes before those sessions ended. Broker and custom sessions compare observations from similar stages of the session and use the corresponding direction. The model blends those observations with a baseline curve. Full-day mode uses a random-walk baseline, and broker and custom sessions use a built-in long-run curve. Recent observations carry more weight as eligible sessions accumulate.

The probability can rise as price approaches a level or as the estimated remaining movement grows. It can fall as the session runs out of time. The live reading can change within a bar, while the model learns from completed sessions. Supported chart periods are M1 through H1. The dashboard shows **Warming up** until it has the session history needed to estimate probabilities, including at least three completed sessions. Readings can differ across brokers, timeframes and session settings.

**How to read the dashboard**

The header highlights the level with the highest estimated probability and shows its price and distance from the current price. The list ranks the available levels by probability. A check mark on a reference level means price has already touched it during this session. The percentage can still estimate a further touch. The countdown uses the session length inferred from recent sessions, and **range 1.20×** means the current high-to-low range is 1.2 times the recent average.

The **Scoreboard** compares the average of historical forecasts with the share of those forecasts that were followed by a touch. It records PDH, PDL, PDC, ONH and ONL on the first bar of the session, and ORH and ORL on the bar where the opening range becomes available. It then checks subsequent bars through the end of each session. For example, a row reading **PDH 40 · 60% → 55%** means that 40 forecasts averaged 60% and 55% of their sessions subsequently touched PDH. The difference is −5 percentage points. The sample count helps put that gap in context.

**Inputs**

* **Trading window.** Choose how to define the trading session. For a custom session, enter the hours in HHMM-HHMM format and select the custom time zone. Set the exchange time zone for broker session hours, the server UTC offset in minutes (1440 uses automatic detection), and the server daylight saving rule. For full-day sessions, set the start in minutes after server midnight.
* **Levels.** Enable or hide each of the ten levels individually. Set the opening range in minutes from the start of the session.
* **Display.** Toggle level lines, set how many bars they extend to the right, and set the level label size. Choose the dashboard position and size, and select the level of detail in the scoreboard. Set **Dashboard position (Off to hide)** to **Off** to hide it. You can also show past session levels or shade the current session.
* **Style.** Choose a color theme. The custom colors control levels above and below price and the accent. You can adjust the level glow and display prices in the labels.
* **Alerts on bar close.** Enable alerts for the first touch of a level, an upward crossing of the configured probability threshold, or both. Set the threshold as a percentage.

**Original indicator.** This is an MQL5 adaptation of *Level Radar [GBB]*, an open-source Pine Script by GoodBadBitcoin. The TradingView script ID is **AmwVr0kF**. The adaptation is distributed under the [Mozilla Public License 2.0](https://mozilla.org/MPL/2.0/ "https://mozilla.org/MPL/2.0/").
