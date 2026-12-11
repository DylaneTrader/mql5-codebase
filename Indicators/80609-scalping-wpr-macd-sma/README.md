# Scalping WPR MACD SMA

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-12-11T06:44Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80609
- **Fichiers** : `ScalpingWPRMACDSMA.mq5`

> M1 scalper: Williams %R (140) arms the trade with the close vs SMA 7, the MACD (24/52/9) histogram turn triggers the entry, exit when the histogram fades. MQL5 port of the TradingView script by girishmanuja.

## Description

One-minute scalping indicator that combines Williams %R, MACD and a simple moving average.

![Scalping WPR MACD SMA](https://c.mql5.com/18/563/ScalpingWPRMACDSMA__1.png "Scalping WPR MACD SMA")

### Rules

* **Arm a buy:** Williams %R (140) crosses up through -94 with the close above SMA 7. The setup is released when %R crosses -40.
* **Buy entry:** the MACD (24 / 52 / 9) histogram turns from negative to positive while armed.
* **Exit long:** as soon as the histogram falls.
* **Shorts** mirror the rules (-6 / -60).

The indicator draws the SMA, entry arrows and exit marks. It is designed for M1 like the original (the M1-only check can be switched off).

Signals are evaluated on closed bars only (no repainting). Popup and push alerts are optional. A matching Expert Advisor is published separately.

**Credit:** MQL5 port of the open-source TradingView script "Scalping with Williams %R, MACD and SMA (1m)" by **girishmanuja**. All credit for the idea goes to the original author.

Test on a demo account first. Past results do not guarantee future results.
