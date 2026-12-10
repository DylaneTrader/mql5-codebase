# Market Structure Swings

- **Catégorie** : Indicators
- **Auteur** : [Winston Teddy Meyn](https://www.mql5.com/en/users/teddymeyn)
- **Publié** : 2026-12-10T04:54Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80813
- **Fichiers** : `Market_Structure_Swings.mq5`

> Confirmed swing highs/lows labelled HH, HL, LH, LL with an optional ATR size filter, BOS and CHoCH marks, a structure-state panel and closed-bar alerts.

## Description

![](https://c.mql5.com/18/564/MSS_XAUUSD_M15__1.png)Market Structure Swings marks the swing points of the chart and reads the market structure from them: higher highs and higher lows in an uptrend, lower highs and lower lows in a downtrend. It shows where structure was broken in the trend direction (break of structure, BOS) and where it was broken against the trend (change of character, CHoCH).

**How swings are found**

A bar is a swing high when its high is above the highs of the Left bars before it and is not exceeded by the Right bars after it (swing lows work the same way with lows). A swing is therefore confirmed only after the Right bars have closed. With the default 5/5 setting the dot and label appear 5 bars after the swing bar. Once confirmed, a swing is never moved or removed: the indicator does not repaint after confirmation. All calculations use closed bars only.

Optional ATR filter: a new swing is kept only if the leg from the previous swing is at least the chosen multiple of ATR (0.5 x ATR(14) by default). This removes small wiggles in quiet markets.

**Labels and structure**

Each confirmed swing high is labelled HH (higher than the previous swing high) or LH (lower). Each swing low is labelled HL or LL. When a bar closes above the last swing high, the structure turns bullish. When a bar closes below the last swing low, it turns bearish. Each swing can be broken only once.

* A break in the direction of the current structure is drawn as a short solid line labelled BOS, from the swing to the breaking bar.
* A break against the current structure is drawn as a dashed line labelled CHoCH and flips the state.
* The state starts as Neutral and becomes Bullish or Bearish at the first break.

**Info panel**

A small corner panel shows the current state (Bullish / Bearish / Neutral), the last swing high and swing low prices, their distance from the current price in points and in ATR multiples (marked "broken" once a close has gone through them), the last break (BOS or CHoCH, up or down) with the number of bars since it, and the ATR value.

**Alerts**

Optional popup and push notification alerts on BOS and/or CHoCH. They fire only when a bar has closed, at most once per bar, and never for historical bars.

**For EA and script users**

Buffers 0 and 1 hold the swing high and swing low prices at the swing bar (EMPTY\_VALUE otherwise). Buffer 2 holds the structure state (+1 bullish, -1 bearish, 0 neutral) and buffer 3 the break event on that bar (+1 bullish BOS, -1 bearish BOS, +2 bullish CHoCH, -2 bearish CHoCH, 0 none). Remember that a swing value is written at the swing bar only Right bars later. When calling iCustom, each "input group" line also takes a parameter slot.

**Other notes**

Works on any symbol and timeframe: forex, gold, indices, oil. History depth is limited to 3000 bars by default and later bars are processed incrementally, so the indicator stays light. All chart objects use the prefix MSS\_ and are removed when the indicator is removed.

The indicator only displays information. It does not open, close or manage trades and makes no claim about future price movement.

**Inputs**

Swing detection

* Left bars (default 5): bars before the swing that it must exceed.
* Right bars (default 5): bars after the swing that must not exceed it. This is the confirmation delay.
* Filter small swings by ATR (default true).
* ATR period (default 14).
* Minimum swing leg size in ATR multiples (default 0.5).
* Bars to calculate (default 3000, 0 = all history).

Display

* Show HH / HL / LH / LL labels (default true).
* Show BOS lines (default true).
* Show CHoCH (trend change) lines (default true).
* Label font size (default 8).
* Bullish colour, Bearish colour, CHoCH line colour.

Panel

* Show info panel (default true).
* Panel corner (default top left), X / Y offset (10 / 25), font size (9).
* Panel background, border and text colours.

Alerts (closed bars only)

* Alert on BOS (default false).
* Alert on trend change (CHoCH) (default false).
* Popup alert (default true).
* Push notification (default false).
