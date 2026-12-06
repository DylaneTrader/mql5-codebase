# Market session indicator lines for scalpers

- **Catégorie** : Indicators
- **Auteur** : [classicaltrading](https://www.mql5.com/en/users/classicaltrading)
- **Publié** : 2026-09-29T10:35Z
- **Mis à jour** : 2026-09-30T07:25Z
- **Source** : https://www.mql5.com/en/code/77813
- **Fichiers** : `MarketSessionPro_Plus920.mq5`, `MarketSessionPro_Plusw3l.mq5`

> Quickly view each and every individual market's open and close times. Very important for short term scalping. I own the copyright, if anyone modifies or uses this it must stay free. Comments and feedback welcome.

## Description

### NB: The latest version (3) includes a total of 24 markets instead of just the original 12. Overview:

Looking at the screenshot, it is easy to see how market openings and closings affect the short term movement of the Gold price. Thus, these lines are very important for short-term scalping. No other indicator that I could find includes all the market times, everyone else seems to focus on the larger markets only.

[![Overview 1](https://c.mql5.com/18/558/Screenshot_2026-09-29_192137__1.png "Overview 1")](https://c.mql5.com/18/558/Screenshot_2026-09-29_192137.png "https://c.mql5.com/18/558/Screenshot_2026-09-29_192137.png")

### What the indicator does

Market Session Pro+ (v2.00) is a chart-window indicator that shows when the world's major markets open and close, drawn straight onto your chart. It covers 12 built-in markets: New York, Shanghai, Euronext, Tokyo, Shenzhen, Mumbai, Hong Kong, London, Toronto, Zurich, Frankfurt and Sydney. There are also two optional custom markets with their own times, colour and DST rule.

**Time handling.**

* Session times are entered in UTC standard time, and each market has its own ± hours adjustment.
* With Auto DST on, the right rule is applied per market: US for New York and Toronto, EU for London, Euronext, Frankfurt and Zurich, and Australian for Sydney.
* The broker's GMT offset is auto-detected or set manually, with a fine-tune in minutes.
* Countdowns run off the server clock, so they always match where the lines sit on the chart.
* Weekend sessions can be skipped, and sessions that wrap past midnight are handled.

**On the chart.**

* Each session gets a vertical open line and an optional close line, with configurable width, style and colour.
* Lines can be semi-transparent, drawn on an overlay so candle highs and lows show through.
* Open lines can snap to the first bar at or after the open time.
* Optional session boxes are a lighter shade of the market colour. They can overlap or be stacked in separate bands.
* Sessions repeat back as far as the visible chart, up to 90 days by default, and only the next upcoming session per market is drawn ahead.
* Small triangle and rectangle markers at the chart edge show opens (filled) and closes (ring), stacked when several markets share a time.
* Optional labels show the market name, the next open or close countdown and the [HH:MM–HH:MM] times. They can sit at the top or bottom and be horizontal or vertical.
* Hovering a line shows a tooltip such as "New York OPEN (09.29 13:00–22:00)".

**Info panel and buttons.**

* The panel lists every market with its colour stripe and a live "Opens in…" or "Closes in…" countdown. Active markets get a green row, and the list is sorted by active first, then soonest to open.
* Six click buttons above and below the panel toggle labels, label position, text orientation, close lines, boxes and time tags. Their state survives timeframe changes.
* You can resize the panel by dragging the corner handle.

![GUI](https://c.mql5.com/18/558/Screenshot_2026-09-29_192344.png "GUI")

**Chart setup.**

* It can switch to a white, grid-free colour scheme and restores your original look when removed.
* On first attach it switches to M5 and applies a zoom level.
* It adds 25% open space on the right for upcoming sessions.

[![Settings 1](https://c.mql5.com/18/558/Screenshot_2026-09-29_192447__1.png "Settings 1")](https://c.mql5.com/18/558/Screenshot_2026-09-29_192447.png "https://c.mql5.com/18/558/Screenshot_2026-09-29_192447.png") [![Settings 2](https://c.mql5.com/18/558/Screenshot_2026-09-29_192457__1.png "Settings 2")](https://c.mql5.com/18/558/Screenshot_2026-09-29_192457.png "https://c.mql5.com/18/558/Screenshot_2026-09-29_192457.png") [![Settings 3](https://c.mql5.com/18/558/Screenshot_2026-09-29_192509__1.png "Settings 3")](https://c.mql5.com/18/558/Screenshot_2026-09-29_192509.png "https://c.mql5.com/18/558/Screenshot_2026-09-29_192509.png") [![Settings 4](https://c.mql5.com/18/558/Screenshot_2026-09-29_192518__1.png "Settings 4")](https://c.mql5.com/18/558/Screenshot_2026-09-29_192518.png "https://c.mql5.com/18/558/Screenshot_2026-09-29_192518.png") [![Settings 5](https://c.mql5.com/18/558/Screenshot_2026-09-29_192528__1.png "Settings 5")](https://c.mql5.com/18/558/Screenshot_2026-09-29_192528.png "https://c.mql5.com/18/558/Screenshot_2026-09-29_192528.png")
