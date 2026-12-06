# Account Information Panel with Daily P/L and Equity Drawdown

- **Catégorie** : Indicators
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-11-16T08:13Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79609
- **Fichiers** : `FXEA_Account_Panel.mq5`

> Shows balance, equity, margin, margin level, floating P/L, today's closed P/L and the drawdown from the equity peak in a small panel on the chart.

## Description

The indicator draws a compact account panel on the chart. It lists the balance, the equity, the used margin, the margin level, the floating profit or loss of open positions, the profit or loss of deals closed today and the drawdown of the equity from its highest value. All amounts are shown in the deposit currency of the account.

Today's P/L is the sum of profit, swap and commission of all buy and sell deals closed since 00:00 server time, read from the trading history. The drawdown is measured from the highest equity seen since the panel was attached to the chart, so it starts at zero and grows only when the equity falls below that peak. The margin level is shown only while margin is in use.

Floating P/L and today's P/L are drawn in the profit colour when they are zero or positive and in the loss colour when they are negative. The drawdown turns to the loss colour when it reaches InpDDWarn percent. The values are refreshed on every tick and every three seconds by a timer, so they stay current on quiet markets.

The panel size and the offsets are scaled by the screen DPI, so the text does not overlap on high-resolution screens. The panel can be placed in any of the four chart corners. All objects are removed when the indicator is deleted from the chart.

**Input parameters**

* **InpCorner** - chart corner the panel is anchored to (default lower left).
* **InpX** - horizontal offset from the corner in pixels at 96 dpi (default 20).
* **InpY** - vertical offset from the corner in pixels at 96 dpi (default 20).
* **InpFontSize** - font size of all labels (default 10).
* **InpTextColor** - colour of the labels (default WhiteSmoke).
* **InpValueColor** - colour of the values (default Gold).
* **InpProfitColor** - colour of a zero or positive P/L (default LimeGreen).
* **InpLossColor** - colour of a negative P/L and of a large drawdown (default Tomato).
* **InpBgColor** - panel background colour (default Black).
* **InpDDWarn** - drawdown in percent from which the drawdown value is shown in the loss colour (default 10.0).

The indicator only draws objects and has no buffers. It does not place or manage trades.

![](https://c.mql5.com/18/561/account_panel.png)

Account information panel on EURUSD H1
