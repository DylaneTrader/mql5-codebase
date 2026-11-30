# Devil Trader AI Lite

- **Catégorie** : Experts
- **Auteur** : [Aakash Sour](https://www.mql5.com/en/users/dkbhai)
- **Publié** : 2026-11-22T18:29Z
- **Mis à jour** : 2026-11-23T07:54Z
- **Source** : https://www.mql5.com/en/code/79905
- **Fichiers** : `DEVIL_TRADER_AI_Lite.mq5`

> Devil Trader AI Lite is an automated Smart Money & Liquidity Expert Advisor engineered exclusively for GOLD (XAUUSD) on M30 and H1 timeframes. It maps Major Demand and Supply Order Blocks, waits for confirmed rejection candles, and applies dynamic ATR Stop-Loss, auto-lot sizing, and trailing stop protection with zero Martingale.

## Description

This Expert Advisor is engineered and calibrated strictly for GOLD (XAUUSD / GOLD) on the M30 (30-Minute) and H1 (1-Hour) timeframes ONLY. It is not intended for forex currency pairs, indices, cryptocurrencies, or lower timeframes (such as M1, M5, or M15). Please attach it exclusively to an XAUUSD / GOLD M30 or H1 chart for intended performance.

> 1. Strategy Overview & Philosophy   Gold (XAUUSD) exhibits unique intraday liquidity sweeps and strong institutional reactions at major higher-timeframe swing levels, while lower timeframes often suffer from spread spikes and false breakouts. Devil Trader AI Lite solves this by focusing strictly on M30 and H1 market structure—filtering out low-timeframe noise and waiting for confirmed institutional order block rejections before executing any trade.
>
> 2. Core Architecture & How It Works   - Exclusive GOLD (M30 & H1) Environment Lock: Built-in symbol and timeframe verification ensures the robot runs exclusively on Gold symbols across M30 and H1 charts, preventing accidental deployment on unsupported instruments or noisy timeframes. - Deep Historical Order Block Mapping: Continuously scans historical swing highs and lows to identify fresh Major Demand (Buy) and Major Supply (Sell) zones, drawing them clearly on the chart for complete visual transparency. - Confirmed Rejection Execution: Rather than placing blind limit orders, the EA monitors price interaction inside active Major Order Blocks and triggers entries only after a closed confirmation candle rejects the zone. - Dynamic ATR Stop-Loss & Auto-Lot Sizing: Automatically computes lot size based on your defined risk percentage per trade, places a volatility-adjusted Stop Loss beyond the Order Block boundary, and targets structured Risk-to-Reward ratios. - Capital Protection & Trailing Management: Operates strictly with one active trade at a time, fixed Stop Loss and Take Profit on every order, optional ATR-based Trailing Stop, and zero Martingale or grid averaging.
>
> 3. Recommended Setup & Inputs - Symbol: XAUUSD / GOLD ONLY - Timeframes: M30 or H1 ONLY - Minimum Recommended Balance: $200+ (Standard, ECN, or Prop Firm Demo/Live accounts) - Default Risk Per Trade: 1.0% (fully customizable in input parameters) - Execution Mode: Run continuously on a stable terminal or VPS during active market sessions.

Disclaimer: Trading Gold involves substantial market risk. Always test the Expert Advisor on a demo account first to familiarize yourself with its M30 and H1 behavior before trading live capital.

CRITICAL RISK & DEMO TESTING WARNING — READ BEFORE USE

DO NOT deploy this Expert Advisor directly onto a Real / Live trading account without thorough testing first!

> 1. Mandatory Demo Testing First: You MUST test Devil Trader AI Lite on a Demo account (on GOLD / XAUUSD M30 and H1 timeframes only) for at least 2–4 weeks to fully understand its entry logic, trade frequency, drawdown behavior, and lot sizing under your specific broker's spread and execution conditions.
>
> 2. Broker & Market Conditions Vary: Historical backtest results do not guarantee future live profits. Slippage, spread widening during high-impact news, and different broker feed settings can significantly affect live execution.
>
> 3. Trade At Your Own Risk: Never risk money you cannot afford to lose. Always start with conservative risk settings (0.5% to 1.0% per trade) and verify proper behavior on a Demo terminal before considering any live capital.
>
> 4. Strategy Tester Backtest Report (GOLD — M30 / H1):
>
> Below is the historical Strategy Tester backtest report demonstrating the EA's trade execution, risk-to-reward profile, and equity curve behavior on Gold. Please note that backtest performance reflects historical market conditions and should be used strictly for analytical reference before running your own demo tests:

[![BACKTEST](https://c.mql5.com/18/562/Screenshot_3__1.png "BACKTEST")](https://c.mql5.com/18/562/Screenshot_3.png "https://c.mql5.com/18/562/Screenshot_3.png")
