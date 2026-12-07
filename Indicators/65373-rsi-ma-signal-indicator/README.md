# RSI MA Signal Indicator

- **Catégorie** : Indicators
- **Auteur** : [Kemran Feitulov](https://www.mql5.com/en/users/x45_c127h263570)
- **Publié** : 2025-10-27T18:58Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/65373
- **Fichiers** : `RSI_MA_Signal.mq5`

> A simple signal indicator based on RSI and Moving Average. Plots Buy/Sell arrows when RSI is above/below 50 and Price is above/below the MA.

## Description

A simple and effective signal indicator for MetaTrader 5.

This indicator combines two classic tools, the RSI and a Moving Average (MA), to identify trend-following signals. It is designed to be a clean, non-repainting visual tool, perfect for manual traders or as a signal source for an

Expert Advisor (EA).

![](https://c.mql5.com/18/170/EURUSDH1__6.png)

STRATEGY LOGIC

The indicator plots an arrow only when both conditions are met:

Buy Signal (Blue Arrow):

1.  The closing price is ABOVE the Moving Average (confirming the uptrend).

2.  The RSI value is ABOVE level 50 (confirming bullish momentum).

Sell Signal (Red Arrow):

1.  The closing price is BELOW the Moving Average (confirming the downtrend).

2.  The RSI value is BELOW level 50 (confirming bearish momentum).

FEATURES

- Clean, commented code.

- All parameters (RSI Period, MA Period) are fully adjustable in the inputs.

- Uses standard MT5 buffers for signals (ideal for use with iCustom() in an EA).
