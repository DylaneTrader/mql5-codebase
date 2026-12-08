# Rsi Engulfing Bar V2

- **Catégorie** : Indicators
- **Auteur** : [Paul Conrad Carlson](https://www.mql5.com/en/users/paultraderone)
- **Publié** : 2024-09-13T07:00Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/52102
- **Fichiers** : `Rsi_Engulfing_Alert_v2.mq5`

> Rsi Indicator

## Description

1. RSI Condition:  
   The Relative Strength Index (RSI) for the current period is below a specified low threshold (RsiLow). This indicates oversold conditions.
2. Candlestick Pattern:  
   It checks for a specific candlestick pattern across three consecutive candles:
   * The current candle (1) closes higher than it opens (bullish)
   * The previous candle (2) closes lower than it opens (bearish)
   * The current candle's close is below the high of the previous candle
3. Price Action:  
   The alert also checks that the current candle's close is above the open of the previous candle, suggesting a potential reversal.
4. Buy Signal:  
   If all conditions are met, the alert generates a "Buy" signal with an up arrow at the low of the current candle.

Rsi Levels 30 - 70 - PLEASE ADD RSI with PERIOD 10 / LVLS 30/70 -  When a engulfing bar occurs below or above the rsi values the alert is triggered -

Full ALERTS !!!

[![n](https://c.mql5.com/18/299/2024-09-13_14_04_40-159101_-_ThinkMarkets-Demo__Demo_Account_-_Hedge_-_TF_Global_Markets_dAust7_Pty___1.png "n")](https://c.mql5.com/18/299/2024-09-13_14_04_40-159101_-_ThinkMarkets-Demo__Demo_Account_-_Hedge_-_TF_Global_Markets_fAustv_Pty___1.png "https://c.mql5.com/18/156/2024-09-13_14_04_40-159101_-_ThinkMarkets-Demo__Demo_Account_-_Hedge_-_TF_Global_Markets_fAustv_Pty_.png")
