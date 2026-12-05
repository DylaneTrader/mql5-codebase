# Premium Discount OTE Zones

- **Catégorie** : Indicators
- **Auteur** : [Cristhian Alexander Gaibor Cuasquer](https://www.mql5.com/en/users/09151993a)
- **Publié** : 2026-11-20T10:20Z
- **Mis à jour** : 2026-11-30T00:23Z
- **Source** : https://www.mql5.com/en/code/79819
- **Fichiers** : `Premium_Discount_OTE_Zones.mq5`

> Premium and discount zones for MT5 on Gold (XAUUSD), forex and indices: dealing range from confirmed swings, equilibrium 50 percent, 25 and 75 percent lines and the OTE band of the last leg. Open source code.

## Description

Buying in the expensive half of a move is where a lot of Gold (XAUUSD) trades go wrong. This indicator takes the last confirmed swing high and swing low as the dealing range, splits it at 50 percent and shades the top half as premium and the bottom half as discount, the way ICT traders read it.

On top it marks the OTE band, 62 to 79 percent of the last leg. If the swing low came first the leg is up and the band sits in discount for buys. If the swing high came first it sits in premium for sells. A swing counts only when 5 bars on each side confirm it, so nothing moves on the forming candle. A second mode uses the highest high and lowest low of the last 100 closed bars.

It only marks where price sits inside the range. It does not say buy or sell. Use it as a filter next to your own entry, for example longs only from discount in an uptrend.

![Premium Discount OTE Zones with the premium and discount boxes, the equilibrium line and the OTE band on a XAUUSD M15 chart in MetaTrader 5](https://c.mql5.com/18/562/xpro_premium_discount_ote_zones.png)

### Settings

* **How the range is found**: last confirmed swing high and swing low (default) or highest and lowest of the last N closed bars.
* **Swing strength**: bars on each side that confirm a swing. Default 5, allowed 1 to 50.
* **Closed bars for the lookback mode**: default 100.
* **Bars the zones extend to the right**: default 15.
* **Show the OTE band** (on), **OTE band start** and **end** in percent of the leg (62 and 79), and its colour.
* **Show the 25 and 75 percent lines**, **Show text labels** and **Fill the boxes**: all on by default. Premium, discount and equilibrium colours can be changed.
* **Alerts**: popup, push and sound, all off by default. They fire once when a closed candle ends in the other half of the range than the candle before it.

### What it needs

Any symbol and any timeframe. It draws with standard chart objects (rectangles, trend lines and text) and never trades. On the first run and on every new bar it recalculates from the history on the chart. Push notifications need your MetaQuotes ID in the terminal options. Wrong inputs stop it with a message in the log.

### Make it yours

Run it on XAUUSD, XAGUSD, EURUSD, GBPUSD, US30 or NAS100 and compare M15, H1 and H4, and swing strength 3, 5 and 10. From an EA you can read it with iCustom: buffer 0 is the range high, buffer 1 the range low, buffer 2 the equilibrium and buffer 3 the zone of each bar (1 premium, -1 discount), buffers 4 and 5 the top and bottom of the OTE band. It fits next to Smart Money Concepts structure, order blocks or fair value gaps: take the setups that form in discount for buys and in premium for sells. XP\_IsSwingHigh, XP\_IsSwingLow and the drawing helpers are small functions you can lift into your own code.

### About this code

Open source. Use it as it is, adapt it, build your own version on top of it. Questions, suggestions and your own tests are welcome in the comments below.

Related: [Order Blocks Zones](https://www.mql5.com/en/code/79271 "https://www.mql5.com/en/code/79271"), [Fair Value Gap Zones Tracker](https://www.mql5.com/en/code/79400 "https://www.mql5.com/en/code/79400"), [Auto Fibonacci Retracement](https://www.mql5.com/en/code/79228 "https://www.mql5.com/en/code/79228"), [Smart Money Concepts BOS CHoCH](https://www.mql5.com/en/code/78847 "https://www.mql5.com/en/code/78847").

### Changelog

v1.0 (2026-11-20): initial release.
