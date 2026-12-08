# Bitcoin Panic Candle Detector

- **Catégorie** : Indicators
- **Auteur** : [Cristhian Alexander Gaibor Cuasquer](https://www.mql5.com/en/users/09151993a)
- **Publié** : 2026-12-08T13:04Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80740
- **Fichiers** : `Bitcoin_Panic_Candle_Detector_v1_00.mq5`

> Bitcoin (BTCUSD) panic candle indicator for MT5. Marks closed candles with a range of 2.5 ATR or more, a close near the low or the high and tick volume twice the average, with arrows and an optional alert. Works on any symbol. Open source code.

## Description

In a Bitcoin (BTCUSD) crash like the one of early December 2026, the moves that matter come in a few huge candles: one bar several times longer than usual, closing on its low, with the busiest tick volume of the day. This indicator marks those panic candles. A candle is marked when its range is at least 2.5 times the ATR of the bar before it, it closes in the last 30% of its range and its tick volume is at least twice the average of the previous 20 bars.

A red arrow above the candle is a panic sell (close near the low). A green arrow below is a panic buy (close near the high), the kind of candle a short squeeze leaves. Only closed candles are checked, so an arrow never moves or disappears. An optional alert fires when a panic candle closes.

A panic candle shows where the pressure was, it does not say the move is over. Tick volume is the number of price changes your broker sends, not real exchange volume.

![Bitcoin Panic Candle Detector on a BTCUSD H1 chart in MetaTrader 5: arrows on panic sell and panic buy candles during a crash](https://c.mql5.com/18/564/xpro_bitcoin_panic_candle_detector.png)

### Settings

* **ATR period**: 14, read on the bar before the candle. **Candle range**: at least 2.5 ATR.
* **Close in the last % of the range**: 30, near the low for a panic sell, near the high for a panic buy. **Panic buy candles**: on.
* **Tick volume filter**: on, at least 2.0 times the average of the last 20 bars. Turn it off to use only range and close.
* **Arrow distance**: 0.3 ATR from the candle. **Bars to scan**: 2000 (0 = all).
* **Alerts**: off by default. Popup, push and sound when a panic candle closes.

### What it needs

Any symbol and any timeframe, made for BTCUSD and other crypto CFDs on M15, H1 and H4. It uses the built-in ATR and the tick volume of the chart. The arrows are buffers 0 (panic sell) and 1 (panic buy), so an EA can read them with iCustom. It never trades. Push notifications need your MetaQuotes ID in the terminal options.

### Make it yours

Run it on BTCUSD and ETHUSD, then on XAUUSD, XAGUSD, US30 or NAS100, and see what price did in the bars after each arrow. Use a panic sell as the trigger for a grid or a Smart Money Concepts liquidity sweep entry, or mark the candle high and low as support and resistance. XP\_PanicSide is one short function you can copy into an EA as a filter.

### About this code

Open source. Use it as it is, adapt it, build your own version on top of it. Questions, suggestions and your own tests are welcome in the comments below. Provided as is, use at your own risk.

Related: [Bitcoin Falling Knife Grid EA](https://www.mql5.com/en/code/80733 "https://www.mql5.com/en/code/80733"), [ATR Stop Loss Take Profit Levels](https://www.mql5.com/en/code/80545 "https://www.mql5.com/en/code/80545"), [PDH PDL Sweep Levels](https://www.mql5.com/en/code/79827 "https://www.mql5.com/en/code/79827"), [Spread Monitor Alert](https://www.mql5.com/en/code/80547 "https://www.mql5.com/en/code/80547").

### Changelog

v1.0 (2026-12-08): initial release.
