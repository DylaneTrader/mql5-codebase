# KSQ Fair Value Gap EA FVG with Regime Detection and Dual SL TP Mode

- **Catégorie** : Experts
- **Auteur** : [Christopher Adie](https://www.mql5.com/en/users/adiec7)
- **Publié** : 2026-04-04T05:48Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/71467
- **Fichiers** : `KSQ_FVG_EA.mq5`

> KSQ Fair Value Gap EA automatically trades institutional FVG zones with built-in regime detection to filter out low-quality setups in ranging markets. STRATEGY Detects 3-bar bullish and bearish FVG patterns. Enters on confirmed pullbacks into the zone. Each FVG fires once only. REGIME FILTER EMA trend bias, ADX strength filter, or both combined. Configurable higher timeframe (M15D1). SL & TP Both support ATR-based or fixed-points mode, set independently. LOT SIZING Fixed lot or % risk-based switchable from inputs. TRADE MANAGEMENT Break-even stop, partial close, and ATR/points trailing stop. RISK PROTECTION Daily and total drawdown kill switches. Max trades per direction cap. Session time filter. It's not yet optimised for any pair

## Description

KSQ Fair Value Gap EA is a fully automated Expert Advisor that

trades institutional Fair Value Gaps (FVGs) with built-in regime

detection to avoid low-quality setups in ranging markets.

━━━ CORE STRATEGY ━━━

Detects bullish and bearish 3-bar FVG patterns and enters when

price pulls back into the unfilled zone. Each FVG is tracked

individually — once traded, it will not fire again.

━━━ REGIME DETECTION ━━━

- EMA Filter — Higher timeframe EMA50/EMA200 bias (configurable TF)

- ADX Filter — Minimum trend strength + DI+/DI- directional check

- Combined Mode — Both conditions must align for a valid signal

- Off Mode — Trade all FVGs without restriction

━━━ STOP LOSS & TAKE PROFIT ━━━

Both SL and TP support two independent modes:

- ATR-Based — Multiplier × ATR for dynamic volatility-adjusted levels

- Fixed Points — Set exact point distance for consistent sizing

━━━ LOT SIZING ━━━

- Fixed Lot — Consistent lot size every trade

- Risk-Based — Auto-calculates lot size from account % risk per trade

━━━ TRADE MANAGEMENT ━━━

- Partial close at mid-TP or configurable R:R level

- ATR or points-based trailing stop

- Max simultaneous trades cap

━━━ RISK PROTECTION ━━━

- Daily drawdown kill switch (%)

- Total drawdown kill switch (%)

- Session time filter (hour-based)

- Push notification and alert support

[![One year back test not yet optimized ](https://c.mql5.com/18/178/WhatsApp_Image_2026-04-04_at_6_17_55_AM__1.jpeg "One year back test not yet optimized ")](https://c.mql5.com/18/178/WhatsApp_Image_2026-04-04_at_6_17_55_AM.jpeg "https://c.mql5.com/18/178/WhatsApp_Image_2026-04-04_at_6_17_55_AM.jpeg")
