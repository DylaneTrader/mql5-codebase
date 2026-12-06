# Session Range Box

- **Catégorie** : Indicators
- **Auteur** : [Pavel Polikarpov](https://www.mql5.com/en/users/krechet233)
- **Publié** : 2026-11-14T12:19Z
- **Mis à jour** : 2026-11-26T16:55Z
- **Source** : https://www.mql5.com/en/code/79524
- **Fichiers** : `SessionRangeBox.mq5`

> Draw Asian, London and New York session ranges as chart boxes with high/low lines, labels and an optional LondonNew York overlap. Configure GMT or broker-server hours and review the latest session statistics in a panel.

## Description

![](https://c.mql5.com/18/561/ss79524.png)Session Range Box is a MetaTrader 5 chart indicator. It draws the Asian, London and New York session ranges as boxes, with high and low lines and a range label. An optional fourth box marks the London / New York overlap. The indicator does not place, modify or close orders.

### What it shows

* A filled box for each enabled session, from the session open to the session close (the current session is drawn to its planned end and updates as a new high or low is printed).
* High and low lines on top of each box, with an optional mid line.
* A label with the session name and the range size, in price units of the symbol.
* A corner panel with the latest session day: high, low and range for Asia, London, New York and the overlap, plus the clock in use.

If you attach the indicator on a Saturday or Sunday, the panel shows the last session day that has bars, not an empty weekend date.

### Default session hours

Session hours are set in GMT by default (the “Hours in GMT” input). The defaults are:

* Asian: 00:00–09:00 GMT
* London: 07:00–16:00 GMT
* New York: 12:00–21:00 GMT
* Overlap: the intersection of London and New York, 12:00–16:00 GMT with these defaults

The panel also prints the broker server’s current offset from GMT, for example “server GMT+2”. You can switch the inputs to broker server time instead of GMT.

These hours do not change automatically for daylight-saving time. When London or New York moves the clock, adjust the start and end hours. The historical boxes of the last few days use the current GMT offset of the server, so a one-hour shift is possible around a DST change.

### Inputs

#### Time

* Hours in GMT (true) or broker server time (false).
* Number of past calendar days to draw, including today (default 5, maximum 20).

#### Each session

* Show or hide the session.
* Start and end hour and minute.
* Box fill colour and high / low line colour.

#### Overlap

Show or hide the London / New York overlap box and its colours. The overlap is disabled automatically if London or New York is hidden, or if the two windows do not intersect.

#### Display

* Fill the rectangle, draw high / low lines, draw the mid line, show labels, show the panel.
* Panel corner, offsets, font size and colours.

### How the range is measured

For each session window the indicator reads the high and low of the bars whose open time falls inside that window. The range is high − low . A point on the symbol is one unit of \_Point ; the label uses the symbol’s digits, not a conversion to pips.

The indicator is easiest to read on M5, M15, M30 and H1. It still runs on H4 or D1, but a session may cover only one or two bars.

### Requirements

* Platform: MetaTrader 5.
* Works on any symbol that has time and OHLC data.
* No DLL calls, no WebRequest and no internet connection.
* Objects are removed when the indicator is removed from the chart.

### About the author

More free XAUUSD tools and my automated gold EA on MQL5 Market:

- Swing Structure ATR (Free) — swing structure + TREND / CHOP regime badge: https://www.mql5.com/en/market/product/208384

- Gold Session Cost Panel (Free) — hourly spread cost vs M5 candle range: https://www.mql5.com/en/market/product/208852

- Golden Sniper XAU v3.40 (from $30/mo rent) — adaptive XAUUSD H1 EA verified on 100% real ticks: https://www.mql5.com/en/market/product/207995
