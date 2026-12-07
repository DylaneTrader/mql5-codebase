# ICT Silver Bullet and Macro Imbalance Filter

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-03-30T04:20Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/71186
- **Fichiers** : `ICT_Silver_Bullet_Filter.mq5`

> An institutional time and price filter that highlights strict macroeconomic trading windows and automatically projects Fair Value Gaps exclusively when institutional volume is present.

## Description

Trading the Smart Money Concepts without proper time alignment is a guaranteed way to become liquidity for algorithmic servers, the market is not constantly seeking fair value because it only triggers true directional moves during specific macroeconomic windows.

[![Print](https://c.mql5.com/18/178/Print_82w.jpg "Print")](https://c.mql5.com/18/178/Print_52c.jpg "https://c.mql5.com/18/178/Print_52c.jpg")

The ICT Silver Bullet concept focuses precisely on these high-probability timeframes where central bank liquidity is injected into the microstructure. This custom indicator was engineered to completely automate the detection of these temporal windows while visually filtering out the structural noise that traps retail traders. It draws the true execution zones directly on your chart and scans the price action to project Fair Value Gaps that form exclusively inside these active timeframes. You do not need to manually calculate your broker server time offset anymore because the underlying algorithm handles the GMT shift dynamically to ensure your session alignment is mathematically perfect.

Identifying an imbalance during a dead session is useless and often leads to false breakouts or immediate reversals. By restricting the visual output only to the specific morning or afternoon macroeconomic windows you are effectively trading alongside the true institutional delivery cycle rather than guessing random chart patterns. The underlying MQL5 code is highly optimized to run exclusively on the recent visible history which prevents any CPU throttling or terminal freezing during intense volatility spikes. Just attach the tool to a lower timeframe like the M5 or M15 and let the macro algorithm highlight where the real order flow is actually happening.
