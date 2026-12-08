# TD Sequential Ultimate MT5

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2025-02-03T06:12Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/55517
- **Fichiers** : `TD_Sequential_Ultimate.mq5`

> TD Sequential Ultimate MetaTrader indicator shows all parts of the TD Sequential method developed by the legendary technical analyst, Tom DeMark. TD Sequential Ultimate displays Buy and Sell Setups, including the Setup Perfection arrows, Buy and Sell Countdowns, including the failed count 13 attempts, and TDST Support and Resistance levels. Unlike many other implementations of the TD Sequential method, this indicator offers multiple improvements:

## Description

**TD Sequential Ultimate MetaTrader indicator** shows all parts of the TD Sequential method developed by the legendary technical analyst, Tom DeMark. TD Sequential Ultimate displays Buy and Sell Setups, including the Setup Perfection arrows, Buy and Sell Countdowns, including the failed count 13 attempts, and TDST Support and Resistance levels. Unlike many other implementations of the TD Sequential method, this indicator offers multiple improvements:

## Input parameters

### Calculation

* **MaxBars** (default = 1000) — how many bars to calculate TD Sequential for. Zero value means that the indicator will calculate its counts for all available bars. The higher the number the slower the indicator will work.

### Display

* **BuySetupColor** (default = clrLime) — color of the Buy Setup counts and Perfection arrows.
* **SellSetupColor** (default = clrRed) — color of the Sell Setup counts and Perfection arrows.
* **CountdownColor** (default = clrOrange) — color of the Countdown values.
* **FontFace** (default = "Verdana") — font face to use for counts.
* **FontSize** (default = 12) — font size to use for counts.
* **ArrowWidth** (default = 2) — arrow size for Setup Perfection.
* **PixelDistance** (default = 3) — vertical distance between count objects in pixels.
* **Prefix** (default = "TDS\_") — text prefix for naming chart objects.

### Alerts

* **AlertOnSetup** (default = false) — trigger alert when Buy/Sell Setup is finished (count #9 is printed).
* **AlertOnPerfecting** (default = false) — trigger alert when Buy/Sell Setup is perfected (an arrow appears).
* **AlertOnCount13** (default = false) — trigger alert when Countdown candle #13 appears.
* **AlertOnSupportResistance** (default = false) — trigger alert when a candle closes above resistance or below support.
* **AlertNative** (default = false) — if *true*, then a native popup alert will be issued each time an alert event occurs.
* **AlertEmail** (default = false) — if *true*, alerts will be sent via email. Email should be properly configured in MetaTrader via *Tools->Options->Email*.
* **AlertNotification** (default = false) — if *true*, alerts will be sent via push-notifications to your mobile device. You need to set up MetaQuotes ID in MetaTrader via *Tools->Options->Notifications* for this to work properly.

[![](https://c.mql5.com/18/158/TD_Sequential_Ultimate__1.png)](https://c.mql5.com/18/158/TD_Sequential_Ultimate.png "https://c.mql5.com/18/158/TD_Sequential_Ultimate.png")
