# Seven-Bar Pressure Flip (SBPF)

- **Catégorie** : Experts
- **Auteur** : [Duy Van Nguy](https://www.mql5.com/en/users/wazatrader)
- **Publié** : 2026-11-22T04:05Z
- **Mis à jour** : 2026-11-24T06:52Z
- **Source** : https://www.mql5.com/en/code/79887
- **Fichiers** : `SBPF_EA.mq5`

> Seven-Bar Pressure Flip (SBPF) is a sell-only Expert Advisor for MetaTrader 5, provided as a research example for XAUUSD on the M15 timeframe. It looks for a bearish reversal candle following positive average candle-body pressure and manages positions using ATR-based stops, a fixed reward-to-risk setting, and a bar-count exit.

## Description

### What ideas is the code based on?

The strategy measures recent buying pressure using the signed body-to-range ratio of each candle: (Close - Open) / max(High - Low) . The average is calculated over the candles immediately preceding the signal candle. With the default settings, these are the seven closed candles before the signal; the signal candle itself is excluded.

A positive average indicates that bullish candle bodies dominated this measure over the selected window. The EA then looks for a bearish candle with a sufficiently large body and range, a close near its low, and a close below the preceding candle's open. ATR is taken from the closed signal candle and used for both signal qualification and stop-distance calculation.

Position sizing uses a fixed lot input. The strategy does not use grid entries, martingale sizing, trailing stops, or breakeven adjustments.  
  
[![](https://c.mql5.com/18/562/943446593362__1.png)](https://c.mql5.com/18/562/943446593362.png "https://c.mql5.com/18/562/943446593362.png")

### How can the indications be interpreted?

The EA evaluates the most recently closed M15 candle once, on the first available tick of a new bar. A sell setup requires all of the following conditions with the default inputs:

1. The average signed body-to-range ratio of the seven candles before the signal is at least 0.30.
2. The signal candle is bearish, with a body of at least 0.70 times ATR(14) and a total range of at least 0.90 times ATR(14).
3. The signal closes within the bottom 25% of its range and strictly below the preceding candle's open.

### Suitable Symbols and Timeframes

The intended research instrument is XAUUSD, including broker-specific gold names such as XAUUSDm. The EA uses the chart symbol rather than a hardcoded symbol name.

For evaluation, select the broker's gold symbol and M15 in the MT5 Strategy Tester, use real ticks, and check trading costs, contract specifications, and execution logs. Test on a demo account before considering live use. This is an educational research example; it does not establish future performance.

### 

###
