# UT Bot Alerts - ATR Trailing Stop with Arrows

- **Catégorie** : Indicators
- **Auteur** : [Deian Ivanov](https://www.mql5.com/en/users/deianivanov)
- **Publié** : 2026-12-07T09:21Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80647
- **Fichiers** : `UT_Bot_Alerts.mq5`

> ATR trailing stop with Buy/Sell arrows, popup and push alerts.

## Description

![UT Bot Alerts on XAUUSD M15](https://c.mql5.com/18/563/UT_Bot_Alerts__1.png "UT Bot Alerts on XAUUSD M15")UT Bot Alerts follows price with an ATR-based trailing stop. A Buy arrow appears when price closes above the stop, and a Sell arrow when it closes below. The stop line changes color with the trend.

Inputs:

* Key value: sensitivity. A lower value gives more signals.
* ATR period
* Use Heikin Ashi close as source
* Show trailing stop line
* Popup alerts / push notifications

The arrows are fixed once the candle closes. Alerts come only for closed candles.

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.

### How it is calculated

1. ATR is calculated with Wilder smoothing over the selected period.

2. nLoss = Key value x ATR.

3. The trailing stop follows price: while price stays above the stop, the stop can only move up to (price - nLoss); while price stays below, it can only move down to (price + nLoss). When price crosses the stop, the stop jumps to the other side.

4. A Buy arrow is drawn on the candle that closes above the stop after being below it, a Sell arrow on the candle that closes below the stop after being above it.

### How to use it

Use the arrows as entry signals in the direction of the trend, and the trailing stop line as a stop loss or exit level. Higher Key values give fewer, longer trends; lower values react faster but give more false signals. On volatile symbols such as XAUUSD, a Key value of 1-2 and ATR 10 on M15-H1 is a good starting point. Combine it with a higher-timeframe trend filter for better results.

### Buffers

0 - Trail Up, 1 - Trail Down, 2 - Buy arrow, 3 - Sell arrow. The arrow buffers can be read from an Expert Advisor with iCustom (EMPTY\_VALUE means no signal).
