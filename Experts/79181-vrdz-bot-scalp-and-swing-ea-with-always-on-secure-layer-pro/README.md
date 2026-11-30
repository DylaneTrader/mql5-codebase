# VrDz Bot Scalp and Swing EA with Always ON Secure Layer Pro Panel

- **Catégorie** : Experts
- **Auteur** : [Rami Abdelouahab](https://www.mql5.com/en/users/ramiabdelouahab)
- **Publié** : 2026-11-04T22:44Z
- **Mis à jour** : 2026-11-05T15:00Z
- **Source** : https://www.mql5.com/en/code/79181
- **Fichiers** : `VrDz_Bot.mq5`

> Lightweight Expert Advisor combining Scalp & Swing logic with an "Always-ON" position-securing layer. Includes a fully interactive on-chart panel with manual trade buttons, risk- based lot sizing, partial close, break-even, trailing stop, swing SL/TP switching, and a one-click "Secure All" tool.

## Description

![](https://c.mql5.com/18/560/2838750909989.png)  

═══════════════════════════════════════════════════════════

  VrDz Bot v1.23 — Scalp/Swing EA with Always-ON Secure Layer

═══════════════════════════════════════════════════════════

📌 OVERVIEW

VrDz Bot is a lightweight Expert Advisor that combines Scalp

and Swing trading logic into a single, panel-driven interface.

Its signature feature is the "Secure All" layer, which locks

profits into the Stop Loss in BOTH modes — no more watching

a winning trade turn red.

The EA does not rely on a fixed strategy signal — it gives you

the tools to trade manually with a full risk-management suite,

while auto-managing open positions in the background.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✨ KEY FEATURES

💰 Lot & Risk Management

   • Fixed lot or risk-% based sizing

   • Max lot cap, margin check before entry

   • Spread & slippage protection

🎯 Smart SL / TP

   • Fixed-point or ATR-based SL/TP

   • Auto-respects broker's minimum stop level

⚡ Scalp ⇄ Swing Toggle (one click)

   • Instantly rewrites SL/TP of ALL open positions

   • Disables scalp-only features (partial, BE, trail)

   • Saves state and restores it when switching back

✂️ Partial Close

   • Close a % of the position at a profit threshold

   • Optional auto SL-to-entry after partial

📈 Trailing Stop & 🛡️ Break-Even

   • Fully configurable in points

   • Disabled automatically in SWING mode

🔒 SECURE ALL (works in both modes)

   • Locks profit into SL for every winning position

   • Skips losing positions automatically

🎛️ Interactive Pro Panel

   • Live RSI / ATR / Spread / PnL / Countdown

   • Manual BUY / SELL buttons

   • Close All / Close Profitable / Close Buys / Close Sells

   • Delete pending orders

   • Toggle No-SL (panic protection)

🎨 Modern Dark UI

   • Cohesive navy/gold theme

   • Enlarged countdown timer with highlight box

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🖥️ PANEL PREVIEW

(Screenshot / GIF placeholder — see attachment)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

⚙️ RECOMMENDED SETTINGS

  Account        : Demo first, then micro-live

  Timeframe      : M5 – M15 (SCALP) / H1 – H4 (SWING)

  Symbol         : Majors (EURUSD, GBPUSD, XAUUSD)

  Risk %         : 1–2% (default 5% is aggressive)

  UseRiskBased   : true (after verifying tick value)

  UseATRStop     : true (adapts to volatility)

  MagicNumber    : unique per chart instance

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📋 CHANGELOG

  v1.23  SECURE works in all modes + unified palette

  v1.22  SWING mode auto-converts open positions

  v1.21  Secure layer ignores losing positions

  v1.20  Countdown timer + risk-based sizing

  v1.00  Initial release

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

⚠️ DISCLAIMER

• Test thoroughly on a DEMO account first.

• No guarantee of profit. Past results ≠ future results.

• Verify `SYMBOL\_TRADE\_STOPS\_LEVEL` with your broker before

  using tight SECURE buffer/lock values.

• The author is not responsible for any financial losses.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

💬 FEEDBACK WELCOME

Bug reports, feature requests and optimization ideas are

encouraged. Please post them in the thread below.

Happy trading! 🚀

![Chart GOLD, M1, 2026.11.04 22:29 UTC, FxPro Markets Ltd., MetaTrader 5, Real](https://charts.mql5.com/44/255/gold-m1-fxpro-markets-ltd.png)[![](https://c.mql5.com/18/560/5941580384396__1.png)](https://c.mql5.com/18/560/5941580384396.png "https://c.mql5.com/18/560/5941580384396.png")
