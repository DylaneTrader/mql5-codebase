# CryptoTrend

- **Catégorie** : Experts
- **Auteur** : [Anatoliy Migachyov](https://www.mql5.com/en/users/339979)
- **Publié** : 2025-06-22T12:07Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/56107
- **Fichiers** : `RiskManager_with_InfoPanel_and_Support.mq5`

> CryptoTrend 1.00 Expert Advisor is an automated trading system designed for trading cryptocurrency (in particular, BTC). Main features: Bollinger indicator: Used to identify market extremes and generate buy and sell signals. Order Block filtering: Allows to find support and resistance levels, which helps to reduce the number of false signals. Self-learning: The entry threshold is adapted depending on the statistics of winning and losing trades, which allows the Expert Advisor to adapt to changing market conditions. Risk management: Calculates stop loss (SL) and take profit (TP) levels based on risk analysis and correlation

## Description

### 1. advisor overview

**CryptoTrend 1.00** is  an automated EA built for BTC trading, optimised for 2024. It uses the following key components:

[![](https://c.mql5.com/18/159/2094118289872__1.png)](https://c.mql5.com/18/159/2094118289872.png "https://c.mql5.com/18/159/2094118289872.png")

[![](https://c.mql5.com/18/159/969731109965__1.png)](https://c.mql5.com/18/159/969731109965.png "https://c.mql5.com/18/159/969731109965.png")

* **Bollinger Indicator:**  
   Helps to identify market extremes. If the price goes beyond the bollinger lines given a certain threshold, an entry signal is generated.
* **Filter by Order Block:**  
   The Expert Advisor finds a support (for longs) or resistance (for shorts) range based on historical data (the number of bars is set by the OB\_Length  parameter  ). This helps to refine the signal and reduce false entries.
* **Self-learning mechanism:**  
   By analysing statistics (number of winning and losing trades), the TrendThreshold entry  threshold is dynamically  adjusted . Thus, the algorithm adapts to changing market conditions.
* **Risk Management:**  
   Stop Loss (SL) and Take Profit (TP) levels are calculated based on the difference between the entry price and the support/resistance level with an aggressive risk:profit ratio.
* **Project support:**  
   In the header of the Expert Advisor there is a link with the caption "Support the project, register!" leading to the[Bybit](https://partner.bybit.com/b/forexmt5 "https://partner.bybit.com/b/forexmt5") page, which allows users to support the developer.
