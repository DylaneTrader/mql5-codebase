# RealSpread ECN Cost HUD

- **Catégorie** : Indicators
- **Auteur** : [Margarita Florencia Del Aguila](https://www.mql5.com/en/users/aipid)
- **Publié** : 2026-12-11T16:22Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80815
- **Fichiers** : `RealSpread_ECN_Cost_HUD.mq5`

> RealSpread ECN Cost HUD is a lightweight MetaTrader 5 chart indicator that displays live execution friction and minimum break-even distance in any chart corner.

## Description

RealSpread ECN Cost HUD is a lightweight MetaTrader 5 chart indicator that displays live execution friction and minimum break-even distance in any chart corner.

**Key Features:**

* **Live Spread and Cash Cost:** Reads current Bid/Ask spread (with safe handling when quotes are missing or crossed) and converts it into account currency for the selected lot size using SYMBOL\_TRADE\_TICK\_VALUE\_LOSS (with fallback to SYMBOL\_TRADE\_TICK\_VALUE) and tick size.
* **ECN Commission and Per-Deal Account-Currency Rounding Audit:** Compares exact quoted round-turn commission (for example, $7.00 per 1.00 lot = $0.035 per side at 0.01L) against per-deal rounding to ACCOUNT\_CURRENCY\_DIGITS (for example, -$0.04 entry + -$0.04 exit = -$0.08, or $8.00/lot effective, +14.3% surcharge in USD; 1 JPY step in JPY accounts).
* **Asset-Aware Minimum Break-Even Distances:** Computes Commission-Only Break-Even Distance (using SYMBOL\_TRADE\_TICK\_VALUE\_PROFIT with fallback) and Full Round-Turn Break-Even Move (Spread + ECN Commission), displaying pips for Forex symbols and ticks or price delta for Metals, Indices, Futures, and Crypto.
* **Self-Healing Multi-Instance Corner HUD:** Dynamically sizes its Consolas panel using TextGetSize() with 63-character label guards, supports all four corners with dual-edge clamping, isolates multiple instances on the same chart via unique prefixes, skips overhead in non-visual Strategy Tester or Optimization passes, and cleans up all objects in OnDeinit().

**Inputs:**

* **InpLotSize (0.01):** Lot size to evaluate (1e-6 to 100000).
* **InpEcnCommPerLotRT (7.00):** Round-turn ECN commission per 1.00 lot in account currency (0 to 1000000).
* **InpModelTwoDealCentRound (true):** Enable per-deal rounding to ACCOUNT\_CURRENCY\_DIGITS for entry and exit deals.
* **InpCorner, InpOffsetX, InpOffsetY, InpFontSize, InpDarkTheme:** HUD placement and visual appearance.

![RealSpread ECN Cost HUD](https://c.mql5.com/18/564/Screenshot_RealSpread_ECN_Cost_HUD__1.png "RealSpread ECN Cost HUD")
