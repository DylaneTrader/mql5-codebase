# Bar Clock - bar-close countdown on the price line, with a server, local or UTC clock

- **Catégorie** : Indicators
- **Auteur** : [Dennis Muchiri Miano](https://www.mql5.com/en/users/mt4egm)
- **Publié** : 2026-12-11T09:54Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80893
- **Fichiers** : `BarClock.mq5`

> A countdown to the close of the current bar in a small tag beside the price, coloured like the forming candle, as on TradingView. A corner clock shows server, local or UTC time with its offset. Every timeframe, a month included; "closed" when the market is.

## Description

Bar Clock shows how long the current bar has left, in a small tag at the right edge of the chart, just under the price line. The tag takes the colour of the forming candle, green while it is up and red while it is down, the way TradingView shows it. A clock in the lower right corner shows the server time, this computer's time or UTC, with its offset.

![Bar Clock on XAUUSD M15: the countdown tag under the price line and the server clock](https://c.mql5.com/18/564/bar_clock.png "Bar Clock on XAUUSD M15: the countdown tag under the price line and the server clock")

**What it does**

* Counts down to the close of the bar on every timeframe, a month included: a month is not a fixed number of days, so the next bar's open is worked out from the calendar.
* Shows the time left as m:ss, h:mm:ss or days and hours, depending on how much is left.
* Uses the trade server's time (TimeTradeServer), which keeps running when no quote arrives. When the bar should have closed and no new bar has opened, as over a weekend, the tag says "closed".
* The clock gives the offset from UTC rounded to a quarter hour, for example "Server 11:02:19 (UTC+2)".

It only draws. It has no buffers, places no orders and reads no account data. Its objects are named TVC\_ and are removed with it.

**Inputs**

* **Instance number**: leave it at 0. A script that adds the indicator to several charts sets it (see below).
* **Show the countdown beside the price**: on by default.
* **Clock in the lower right corner**: off, server time (default), this computer's time or UTC.
* **Tag colour while the bar is up / down**, **Tag text colour**.
* **Clock text colour**: None uses the chart's text colour.
* **Font size**: 6 to 16 (default 8).

**Adding it from a script**

A copy that a script puts on another chart with iCustom and ChartIndicatorAdd gets the script's chart from ChartID(), not its own. So each copy gives itself a short name with a number no other copy has, and draws on the chart whose indicator list shows that name. For the same symbol, timeframe and inputs, iCustom returns the copy it already has, so a script that adds the indicator to two charts of the same symbol and timeframe must pass a different first parameter (the instance number) each time. Otherwise both charts share one copy, and it draws on one of them only.

Questions and ideas: post in the comments.
