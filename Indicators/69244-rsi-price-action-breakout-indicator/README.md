# RSI Price Action Breakout Indicator

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-03-12T13:58Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/69244
- **Fichiers** : `RSI_Price_Action_Breakout.mq5`

> A high-precision trend reversal indicator combining RSI exhaustion zones with candlestick breakout patterns.

## Description

RSI Price Action Breakout is a technical indicator designed to filter market noise and identify high-probability reversal points. Unlike standard oscillators, this tool does not signal immediately upon overbought/oversold conditions; instead, it waits for a Price Action confirmation (Breakout/Engulfing) to validate the entry.

**Engineering Logic**

The algorithm operates on a strict two-step validation process:

1. Condition A (Setup): The RSI (Relative Strength Index) must breach the defined thresholds (Default: 70 for Overbought, 30 for Oversold). This indicates potential exhaustion.

2. Condition B (Trigger): A reversal candlestick pattern must occur.

-  For Sells: The price must close below the previous candle's low (Engulfing structure).

-  For Buys: The price must close above the previous candle's high.

Key Features

-  Zero-Repaint: Arrows are plotted only after the candle closes.

-  Buffer Architecture: Optimised for iCustom calls within Expert Advisors.

-  Visual Efficiency: Clean chart overlay with distinct buy/sell signals.

Parameters

-  InpRSIPeriod (14): Period for the Relative Strength Index calculation.

- InpRSIOverbought (70): Level to monitor for selling opportunities.

-  InpRSIOversold (30): Level to monitor for buying opportunities.

Usage Recommendations

This indicator is best used as a filter for scalping strategies on M1/M5 timeframes or as a confirmation signal for Swing Trading on H1.

[![Cover_RSI](https://c.mql5.com/18/176/Cover_RSI__1.png "Cover_RSI")](https://c.mql5.com/18/176/Cover_RSI.png "https://c.mql5.com/18/176/Cover_RSI.png")
