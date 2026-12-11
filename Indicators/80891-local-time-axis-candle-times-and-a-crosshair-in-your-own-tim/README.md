# Local Time Axis - candle times and a crosshair in your own time zone

- **Catégorie** : Indicators
- **Auteur** : [Dennis Muchiri Miano](https://www.mql5.com/en/users/mt4egm)
- **Publié** : 2026-12-11T10:19Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80891
- **Fichiers** : `LocalTime.mq5`

> Shows candle times in this computer's local time, on every timeframe, in a thin axis under the chart, and a crosshair that follows the mouse with the candle's local date and time and the price, as on TradingView. Past candles get the server offset of their own date.

## Description

MetaTrader labels candles in the broker's server time. If you live in another time zone, every session open has to be worked out in your head. This indicator draws a second time axis under the chart in this computer's local time, and a crosshair that follows the mouse with the candle's local date and time and the price under the cursor, the way TradingView does.

![The same XAUUSD M15 bars: the local-time axis (top) and MetaTrader's server-time scale (bottom)](https://c.mql5.com/18/564/local_time.png "The same XAUUSD M15 bars: the local-time axis (top) and MetaTrader's server-time scale (bottom)")

In the picture the computer is one hour ahead of the server: the candle MetaTrader labels 21:15 is labelled 22:15 local time. The crosshair is not shown: it appears when you move the mouse over the chart.

**What it does**

* Draws its own axis in a thin subwindow at the bottom of the chart, so it covers no candle, and hides the terminal's server-time scale while it runs. The scale comes back when the indicator is removed.
* Labels the axis like TradingView: times within a day, the day and month where the date changes, months and years on higher timeframes. Labels never overlap.
* The crosshair shows the candle's full local date and time at the bottom and, optionally, a horizontal line with the price at the right.
* Daily, weekly and monthly candles are server trading days. They are labelled by their date and not shifted.

**Time zones**

* Local offset: this computer's clock, TimeLocal() minus TimeGMT().
* Server offset now: TimeTradeServer() minus TimeGMT(), rounded to a quarter hour. It is read again every 5 seconds, because a value read before the terminal has synchronised with the server is wrong.
* Past candles: most brokers keep New York close, GMT+2 in the US winter and GMT+3 in the US summer. On such a server ("Auto", the default) each candle gets the offset of its own date. On any other server, or with "Fixed", today's offset is used for all of history.
* Your own zone's daylight saving changes are not modelled: past candles use today's local offset.

It only draws. It has no buffers, places no orders and reads no account data. Its objects are named DLT\_ and are removed with it.

**Inputs**

* **Instance number**: leave it at 0. A script that adds the indicator to several charts sets it.
* **Server clock for past candles**: Auto (New York close servers follow US daylight saving) or Fixed.
* **Hide the server-time scale**: on by default.
* **Crosshair that follows the mouse**, **Horizontal line and price at the cursor**: both on.
* **Axis text colour**: None uses the chart's text colour. **Crosshair tag background**, **tag text**, **line colour**.
* **Font size**: 6 to 14 (default 8).

**Adding it from a script**

A copy that a script puts on another chart with iCustom and ChartIndicatorAdd gets the script's chart from ChartID(). This one then takes the first chart with its symbol and timeframe that carries it and that no other copy has claimed. Claims are temporary terminal global variables set with GlobalVariableSetOnCondition. Pass a different first parameter (the instance number) for each chart, because for the same symbol, timeframe and inputs iCustom returns the copy it already has.

Questions and ideas: post in the comments.
