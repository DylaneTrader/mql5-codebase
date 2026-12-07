# RSI MA Signal Indicator

- **Catégorie** : Indicators
- **Auteur** : [Kemran Feitulov](https://www.mql5.com/en/users/x45_c127h263570)
- **Publié** : 2025-11-27T13:25Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/65365
- **Fichiers** : `RSI_MA_Signal.mq5`

> A simple signal indicator based on RSI and Moving Average. Draws Buy/Sell arrows when RSI is above/below 50 and Price is above/below MA.

## Description

A simple and effective signal indicator for MetaTrader 5.

This indicator combines two classic tools, RSI and Moving Average (MA), to identify trend following signals. It is designed as a clean, non-drawing visual tool that is ideal for manual trading or as a source of signals for an Expert Advisor (EA).

EA (EA).

![](https://c.mql5.com/18/170/EURUSDH1__5.png)

STRATEGY LOGIC

The indicator draws an arrow only when both conditions are met:

Buy signal (Blue arrow):

1. The closing price is OUTSIDE the Moving Average (confirming an uptrend).

2. The RSI value is above the 50 level (confirming the bullish momentum).

Sell Signal (Red Arrow):

1. The closing price is LOWER than the moving average (confirming the downtrend).

2. The RSI value is LOWER than the 50 level (confirming the bearish momentum).

FEATURES

- Clean, commented code.

- All parameters (RSI Period, MA Period) are fully customisable in the input data.

- Uses standard MT5 buffers for signals (ideal for use with iCustom() in an EA).
