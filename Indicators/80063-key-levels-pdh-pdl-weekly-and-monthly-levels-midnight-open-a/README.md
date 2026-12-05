# Key Levels: PDH/PDL, weekly and monthly levels, midnight open, Asian range, sweeps

- **Catégorie** : Indicators
- **Auteur** : [Muhammad Muqeem Korejo](https://www.mql5.com/en/users/korejo123)
- **Publié** : 2026-11-25T19:29Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80063
- **Fichiers** : `KeyLevelsSweeps.mq5`, `BrokerTime.mqh`

> Previous day, week and month high and low, New York midnight open, period opens and the Asian range, with sweep marks and one alert per level. Day from broker or New York time. No repaint, buffers for EAs.

## Description

Many traders mark the same few levels every morning: the high and the low of the previous day, of the previous week and of the previous month, the open of the day, and the range of the Asian session. Price often reacts at these levels, and a quick move through a level that closes back on the other side (a sweep) is a setup that many people watch. This indicator draws all of them for you, on every timeframe, and tells you when a level was swept or broken.

![Key Levels on a XAUUSD M15 chart: previous day and week levels, midnight open, Asian range and sweep marks](https://c.mql5.com/18/562/keylevels.png "Key Levels on a XAUUSD M15 chart: previous day and week levels, midnight open, Asian range and sweep marks")

**Files**

* KeyLevelsSweeps.mq5 - the indicator.
* BrokerTime.mqh - the time zone class (the same file as in the code "Broker Time"). Put both files in the same folder and compile the indicator.

**What is drawn**

* Previous day high and low (PDH, PDL), previous week high and low (PWH, PWL), previous month high and low (PMH, PML).
* New York midnight open (00:00 New York, often called the true day open), day open, week open and month open as dotted lines.
* The Asian range (high and low of 20:00 to 00:00 New York by default; both hours are inputs).
* Every level as a line across its own period for the last 40 days (an input), so you can see how price behaved at the levels in the past.
* A label at the right edge with the name and the price. A level that has been swept or broken in the current period says so in its label ("PDH swept", "PWL broken"). Labels of levels that are very close are joined into one line, so they do not cover each other.
* Sweep marks: an arrow at the bar that traded through a high or low level and closed back inside, with the name of the level next to it.

**When does the day start**

The previous day high and low depend on where the day starts, and this is the most common reason why two key level tools show different numbers. You can choose:

* Broker midnight (the short Sunday session of some brokers is added to Monday, so Monday's "previous day" is Friday).
* New York midnight 00:00.
* 17:00 New York, the start of the forex day (the default).

For the New York options the class BrokerTime finds the clock of your broker from the Friday closes in the history, with the right summer time for every date (US and European summer time start on different dates). It can also be set by hand.

**No repaint**

* Every level is known when its line starts: the previous day, week and month are finished, an open does not change once the period has started, and the Asian range is drawn only after the Asian session has ended.
* Sweeps, breaks and alerts are decided only on closed bars. A mark, once drawn, is never moved or removed.
* The levels are built from M15 bars, so they are the same on M1, M15, H1 or H4.

**Sweeps, breaks and alerts**

* Sweep of a high level: the bar trades above the level and closes at or below it. Sweep of a low level: the bar trades below the level and closes at or above it.
* Break: a close beyond the level.
* Only the first event of each level in each period is used, so you get one alert per level per period, not an alert on every bar.
* Optional pop-up alert and push notification.

**For Expert Advisors**

Buffers 12 to 23 hold the exact values (empty when a level is switched off or not known): 12 PDH, 13 PDL, 14 PWH, 15 PWL, 16 PMH, 17 PML, 18 New York midnight open, 19 day open, 20 week open, 21 month open, 22 Asian high, 23 Asian low. Buffer 24 is set (to the high) on a bar that swept a high level, buffer 25 (to the low) on a bar that swept a low level. Buffers 0 to 11 are the drawn lines (empty on the first bar of each period, so the lines have no vertical steps); use 12 to 23 in your code.

When you call the indicator with iCustom, each "input group" counts as one parameter: pass a string for it, for example iCustom(\_Symbol, \_Period, "KeyLevelsSweeps", "Day", 2, 0, 2.0, ...).

Inputs: day start, broker clock, which levels, Asian session hours, days to draw, sweep marks and their text, labels (price, distance, font size), six colours, alerts.

**How it was tested**

* An independent calculation in Python (own code, New York time from the IANA time zone database through zoneinfo) rebuilt every level from the exported M15 bars and compared it with the buffers, for three setups on a demo account: EURUSD H1 with the day from 17:00 New York, XAUUSD M15 with the day from New York midnight, GBPUSD M5 with the day from broker midnight. 74,964 level values compared, 0 differences. The sweep marks of 6,247 bars were rebuilt the same way: 0 differences.
* Repaint test: on every new bar, a test Expert Advisor saved the values of the bar that had just closed (what an EA sees at that moment). At the end of the test the same bars were read again. 87,458 values compared, 0 changed.
* Validator-style runs in the Strategy Tester: EURUSD H1, XAUUSD D1, GBPUSD M30 and EURUSD M1 (663,241 bars): no errors. Nothing is drawn in a Strategy Tester run without visualization, but all buffers are calculated.
* The screenshot is a real XAUUSD M15 chart of a demo account.
