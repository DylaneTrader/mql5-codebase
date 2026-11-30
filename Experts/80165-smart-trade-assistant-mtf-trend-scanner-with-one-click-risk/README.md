# Smart Trade Assistant - MTF Trend Scanner with One-Click Risk Trading

- **Catégorie** : Experts
- **Auteur** : [Blessing Samuel Olasunkanmi](https://www.mql5.com/en/users/samuelolasunkan)
- **Publié** : 2026-11-28T03:44Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80165
- **Fichiers** : `SmartTradeAssistant.mq5`

> Scans the trend on M5, M15, H1, H4 and D1, shows market bias, volatility, session and previous-day levels in one clean panel, and opens trades with one click using a risk-based lot, ATR stop loss and R:R take profit.

## Description

Smart Trade Assistant puts a complete market read and correct risk management on one chart. It is built for manual traders who want to see the bigger picture quickly and size every trade correctly.

Important: the EA never trades by itself. Every trade is started by you with a button, and a confirmation window shows the lot, stop loss, take profit and money at risk before anything is sent.

MARKET ANALYSIS (updated every second)

- Trend by timeframe: M5, M15, H1, H4 and D1 are each marked UP, DOWN or FLAT (price vs EMA 50 and EMA 50 vs EMA 200, on the last closed bar), with the RSI value

- Market bias: a colored status shows STRONG BULLISH, BULLISH, MIXED, BEARISH or STRONG BEARISH, based on how many timeframes agree (score from -5 to +5)

- Volatility: current ATR compared with its average, shown as LOW / NORMAL / HIGH with a bar

- Session: Asia, London, New York or the London + New York overlap (GMT)

- Spread in points

- Previous day high and low, shown in the panel and drawn on the chart as dotted lines

ONE-CLICK TRADING

- BUY and SELL buttons

- Two lot modes, switched with one click on the panel:

RISK %: lot calculated from your risk % of balance, using the broker's own profit calculation (works on forex, gold, indices and synthetic indices). The lot is rounded DOWN, so you never risk more than planned.

FIXED: choose the lot yourself with the - / + buttons or type it in the lot box. The panel shows how much money that lot risks with the current stop loss.

- Stop loss = ATR x multiplier (never closer than the broker stops level)

- Take profit = stop loss x R:R

- CLOSE ALL button closes only the trades of this EA on this symbol

- Panel shows open trades of this EA and their floating result

DESIGN

- Clean dark card panel with sections and colored values

- Dark chart theme that is saved on start and restored when the EA is removed

- Sizes scale correctly on high-DPI screens

Inputs:

- Analysis: EMA periods, RSI period, ATR period, bars for average ATR, draw previous-day levels

- One-click trading: lot mode, risk %, fixed lot, SL (x ATR), R:R, max lot, allow minimum lot, confirmation, magic number, slippage

- Panel: position, width, dark chart style

How to use:

1. Copy SmartTradeAssistant.mq5 to MQL5\Experts and compile it.

2. Attach it to a chart and allow Algo Trading.

3. Choose RISK % or FIXED lot on the panel.

4. Read the panel. When you decide to trade, press BUY or SELL and confirm.

Note: The market bias is information to support your own decisions. It is not a signal and not a guarantee of any result. Test on a demo account first.

Screenshots to upload (take them yourself, demo account):

1. The panel on XAUUSD with the previous-day lines

2. The confirmation window after pressing BUY

3. The panel with an open trade (Open trades row)

4. The inputs window

[![](https://c.mql5.com/18/562/Screenshot_2026-11-28_042831__1.png)](https://c.mql5.com/18/562/Screenshot_2026-11-28_042831.png "https://c.mql5.com/18/562/Screenshot_2026-11-28_042831.png")[![](https://c.mql5.com/18/562/Screenshot_2026-11-28_043242__1.png)](https://c.mql5.com/18/562/Screenshot_2026-11-28_043242.png "https://c.mql5.com/18/562/Screenshot_2026-11-28_043242.png")[![](https://c.mql5.com/18/562/Screenshot_2026-11-28_043548__1.png)](https://c.mql5.com/18/562/Screenshot_2026-11-28_043548.png "https://c.mql5.com/18/562/Screenshot_2026-11-28_043548.png")[![](https://c.mql5.com/18/562/Screenshot_2026-11-28_043602__1.png)](https://c.mql5.com/18/562/Screenshot_2026-11-28_043602.png "https://c.mql5.com/18/562/Screenshot_2026-11-28_043602.png")
