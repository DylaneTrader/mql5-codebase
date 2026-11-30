# Market Replay Tool

- **Catégorie** : Experts
- **Auteur** : [Ahmad Arju Sholeh](https://www.mql5.com/en/users/arju0612_)
- **Publié** : 2026-08-29T00:46Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/76669
- **Fichiers** : `Replay_Tool.mq5`

> Market Replay Tool is an MT5 utility that seamlessly merges a Market Replay simulator with interactive TradingView-style Long & Short drawing tools. It allows traders to backtest strategies on historical data with adjustable playback speeds, while effortlessly mapping out risk-to-reward setups using dynamic, draggable entry, stop-loss, and take-profit visual boxes directly on the chart.

## Description

### **How to Use**

**1. Initialization** Attach the EA to your normal chart (e.g., BTCUSD). The EA will automatically create and load a custom replay symbol (e.g., BTCUSD \_REPLAY ). Open this new custom chart.

[![](https://c.mql5.com/18/183/3748314031966.png)](https://c.mql5.com/18/183/3748314031966.gif "https://c.mql5.com/18/183/3748314031966.gif")

**2. Starting the Replay** On the Replay Panel (top-left), click **"SELECT"**. A yellow vertical line will appear; drag it to your desired starting date. Once positioned, click **"LOAD DATA"**, then click **"PLAY"** to start the simulation.

[![](https://c.mql5.com/18/183/3381836378324.png)](https://c.mql5.com/18/183/3381836378324.gif "https://c.mql5.com/18/183/3381836378324.gif")

**3. Playback Controls** Use the speed multiplier buttons (0.5x to 20x) to adjust how fast the candles form. You can pause anytime or use the skip buttons ( +10 , -10 , << , >> ) to jump forward or backward quickly.

**4. Drawing Trade Setups (Long/Short)** Go to the Drawing Toolbar (bottom-right). Click **"LONG"** or **"SHORT"**.

* **Click once** on the chart to set your Entry price.
* **Move your mouse** to determine the Stop Loss distance.
* **Click again** to confirm and lock the setup (Take Profit is generated automatically).
* **Adjust dynamically:** You can drag the Entry, Stop Loss, or Take Profit lines at any time to modify the setup.

***⚠️ Important Note on Chart Settings:***

To ensure the replay tool can load deep historical data without truncation, please verify your MetaTrader 5 chart settings. Navigate to **Tools > Options > Charts** from the top menu, and set **"Max bars in chart"** to **Unlimited** (or at least 1,000,000). If this limit is set too low, older historical data may not load correctly during the replay session.
