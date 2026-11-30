# NY Open Candle: The Basics

- **Catégorie** : Experts
- **Auteur** : [Aleksei Labuzin](https://www.mql5.com/en/users/leshii)
- **Publié** : 2026-11-13T13:47Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/78392
- **Fichiers** : `NYOpenCandleBasic.mq5`

> A basic expert advisor that trades in the direction of the 9.30 am New York 5-minute candle on index CFDs (US100 / NAS100). One trade per day, fixed stop-loss and take-profit levels, forced closure; no martingale or grid strategy.

## Description

This is a brief educational example of an opening-candle strategy. Each day, the EA waits for the M5 candle that marks the start of the New York session (9.30 am New York time, 4.30 pm on most broker servers that close at New York time). If the candle body is larger than the sum of its wicks and its tick volume is above 1.5 times the average of the previous 20 bars, the EA opens a single trade in the direction of the candle with a fixed stop loss and take profit. The position is closed by the selected hour at the latest.

What it does

- One trade per day; at most one open position.

- Fixed stop loss and take profit in price units (default 30 / 120, designed for index prices around 20,000; for other symbols, the distances are scaled according to price).

- Lot size is calculated based on the risk capital and the stop distance (or a fixed lot) and is reduced if the free margin is insufficient.

- Forced closure at the selected time.

- No martingale, grid, averaging or hedging.

Inputs

- InpRiskMoney, InpUseFixedLot, InpFixedLot: position size.

- InpSlPoints, InpTpPoints: stop loss and take profit.

- InpCandleHour, InpCandleMinute: broker-server time of the 9.30 New York candle. Check this with your broker: it is the M5 candle with the volume spike at the New York open.

- InpUseVolFilter, InpVolMaLen, InpVolMult: tick-volume filter.

- InpCloseHour: forced close time.

Honest results

MetaTrader 5 Strategy Tester, USTEC M5, every tick, 2025, default settings, deposit 10,000, risk 100 per trade: 91 trades, net profit +2,559, profit factor 1.41, 29.7% winning trades, maximum balance drawdown 7.3%, longest losing streak 10 trades. My own test using M1 data from 2023–2026 also yielded a profit factor of around 1.4, although the figure for 2023 was close to zero. Spreads, slippage and variations in broker data will affect these figures. This is an educational example, not a trading recommendation, and no profit is guaranteed.

A more comprehensive version, featuring break-even and profit lock functions, monthly loss and profit limits, and optional trend and volatility filters, is available on the MQL5 Market.

[![Strategy Tester report: USTEC M5, 2025, default settings](https://c.mql5.com/18/559/ni5cpl_whglcz0b_2026-10-14_lk11_23_40sPM.png "Strategy Tester report: USTEC M5, 2025, default settings")](https://c.mql5.com/18/559/oqesdk_qd4z1l4a_2026-10-14_fz11_23_401PM.png "https://c.mql5.com/18/559/oqesdk_qd4z1l4a_2026-10-14_fz11_23_401PM.png") [![Balance and equity curve in the Strategy Tester, 2025](https://c.mql5.com/18/559/r0clz4_vbhphp8z_2026-10-14_no11_23_460PM.png "Balance and equity curve in the Strategy Tester, 2025")](https://c.mql5.com/18/559/elge3o_ekj4xwij_2026-10-14_te11_23_46wPM.png "https://c.mql5.com/18/559/elge3o_ekj4xwij_2026-10-14_te11_23_46wPM.png")
