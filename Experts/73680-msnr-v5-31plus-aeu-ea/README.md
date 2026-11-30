# MSNR v5.31Plus AEU EA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2026-06-05T06:58Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/73680
- **Fichiers** : `MSNR_v531Plus_AEU1.mq5`

> MSNR v5.31Plus AEU EA is an Expert Advisor for MetaTrader 5 based on Malaysian SNR body levels, Smart Money reaction logic, liquidity sweep, MISS, engulfing confirmation, trendline confluence, QML, CRT and DOL target projection. The EA is designed for XAUUSD and works best on the M5 timeframe. It scans higher timeframes such as W1, D1, H4 and H1 to build important support and resistance zones, then waits for price action confirmation on the execution timeframe. Main features: - Malaysian SNR body-level detection. - Higher-timeframe support and resistance scan. - Liquidity sweep, MISS and engulfing confirmation. - Trendline, QML, breakout-retest and CRT logic. - Confluence cluster system. - Session filter for Asia, Europe and US trading hours. - Risk management by account percentage. - Partial close at selected R multiple. - Break-even and safety guard options. Recommended settings: Symbol: XAUUSD Timeframe: M5.

## Description

MSNR v5.31Plus AEU EA is an Expert Advisor for MetaTrader 5 based on Malaysian SNR body levels, Smart Money reaction logic, liquidity sweep, MISS, engulfing confirmation, trendline confluence, QML, CRT and DOL target projection.

The EA is designed mainly for XAUUSD on the M5 timeframe. It scans higher timeframes such as W1, D1, H4 and H1 to build important support and resistance zones, then waits for price action confirmation on the execution timeframe.

Main features:

[![](https://c.mql5.com/18/180/MSNR_v31Plus_AEU__2.png)](https://c.mql5.com/18/180/MSNR_v31Plus_AEU__1.png "https://c.mql5.com/18/180/MSNR_v31Plus_AEU__1.png") [![](https://c.mql5.com/18/180/Report__4.png)](https://c.mql5.com/18/180/Report__1.png "https://c.mql5.com/18/180/Report__1.png") [![](https://c.mql5.com/18/180/Report1__2.png)](https://c.mql5.com/18/180/Report1__1.png "https://c.mql5.com/18/180/Report1__1.png")

- Malaysian SNR body-level detection.

- Higher-timeframe support and resistance scan.

- Liquidity sweep, MISS and engulfing confirmation.

- Trendline, QML, breakout-retest and CRT logic.

- Confluence cluster system.

- Asia, Europe and US session filter.

- Risk management by account percentage.

- Partial close and break-even options.

- Safety guard for losing streak and drawdown control.

- Clean dashboard and key level display.

- CSV export for backtest deals, signal logs and closed trades.

Recommended settings:

- Symbol: XAUUSD or broker gold symbol such as XAUUSDm.

- Timeframe: M5.

- Account type: Hedging or Netting.

- Risk: 0.5% to 1.00% per trade.

- Spread: use a broker with stable gold spread and good execution.

How it works:

The EA does not trade from one signal only. It waits for multiple confirmation layers around the same price zone. A valid setup may include SNR touch, liquidity sweep, MISS, engulfing candle, trendline reaction, GAP SNR, QML or CRT confirmation.

Take profit logic:

The EA can use DOL targets such as previous day high, previous day low, previous week high, previous week low and recent swing liquidity. If no suitable DOL target is available, it can use a risk-reward projection as a fallback.

Risk warning:

This Expert Advisor is intended for research, strategy testing and educational use. Backtest results may vary depending on broker spread, symbol specification, execution model and historical data quality. Always test the EA on a demo account before using it on a live account.
