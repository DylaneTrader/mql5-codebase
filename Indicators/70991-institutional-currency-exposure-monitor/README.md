# Institutional Currency Exposure Monitor

- **Catégorie** : Indicators
- **Auteur** : [Amanda Vitoria De Paula Pereira](https://www.mql5.com/en/users/kayruyuta)
- **Publié** : 2026-03-24T22:46Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/70991
- **Fichiers** : `Exposure_Monitor.mq5`

> An institutional-grade dashboard that breaks down your open positions and calculates your true net lot exposure per individual currency, preventing invisible systemic risks and over-leveraging.

## Description

In professional quantitative trading, evaluating individual setups is only half the battle. The biggest blind spot for retail traders is invisible systemic correlation. You might think you are diversified by trading EURUSD, GBPUSD, and AUDUSD simultaneously, but in systemic reality, you are heavily stacking risk against the US Dollar. If a major USD news event occurs, your perfectly calculated individual stop losses will all trigger at once.

The Institutional Currency Exposure Monitor is a lightweight on-chart dashboard designed to solve this exact problem. It scans every open position in your account, breaks down the pairs into their base and quote currencies, and calculates your true net exposure in lots.

[![print](https://c.mql5.com/18/178/Captura_de_tela_2026-03-24_194337__1.jpg "print")](https://c.mql5.com/18/178/Captura_de_tela_2026-03-24_194337.jpg "https://c.mql5.com/18/178/Captura_de_tela_2026-03-24_194337.jpg")

**Core Features:**

* **Net Exposure Calculation:** If you are Long 1.0 lot of EURUSD and Short 0.5 lots of USDJPY, the monitor calculates your exact net directional exposure for EUR, USD, and JPY independently.
* **Systemic Risk Visualization:** Instantly see if your portfolio is dangerously over-leveraged on a single currency, allowing you to hedge or close trades before a systemic shock wipes out your account.
* **Universal Compatibility:** Works seamlessly with manual trades and positions opened by any Expert Advisor. It accounts for both Netting and Hedging account types.

**How to Read the Dashboard:**

* A positive number (e.g., +2.50) means you are net LONG on that specific currency.
* A negative number (e.g., -1.00) means you are net SHORT on that specific currency.
* If the number turns red, it indicates a high exposure warning (customizable in inputs).

**Input Parameters:**

* **Warning\_Threshold\_Lots:** The net lot size at which a currency's exposure turns red on the dashboard to warn you of high systemic risk.
* **Corner / X\_Offset / Y\_Offset:** Fully customizable dashboard positioning.
