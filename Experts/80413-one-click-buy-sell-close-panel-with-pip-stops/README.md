# One-Click Buy Sell Close Panel with Pip Stops

- **Catégorie** : Experts
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-12-03T00:04Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80413
- **Fichiers** : `OneClickTradePanel.mq5`

> Chart panel Expert Advisor with BUY, SELL and CLOSE buttons. Market orders use a fixed lot with stop loss and take profit in pips, and the panel shows the floating profit of its trades.

## Description

This Expert Advisor adds a small trading panel to the chart. The BUY and SELL buttons send a market order with a fixed lot, and the stop loss and take profit are placed at a distance in pips from the entry price. The CLOSE button closes the positions opened by the panel on the chart symbol.

Under the buttons the panel shows the lot, the stop distances, the number of open panel positions and their floating profit including swap. The panel is scaled for high DPI screens, so the buttons keep their proportions on large monitors.

![](https://c.mql5.com/18/563/cb5_OneClickTradePanel.png)

Fig. 1. The panel on a EURUSD H1 chart

### Input parameters

* **InpLot** - lot size of each order; it is rounded down to the volume step of the symbol and kept within the minimum and maximum volume.
* **InpSLPips** - stop loss distance in pips; 0 means no stop loss.
* **InpTPPips** - take profit distance in pips; 0 means no take profit.
* **InpMagic** - magic number of the panel trades; the CLOSE button and the information line use only positions with this number.
* **InpDeviation** - maximum price deviation in points.
* **InpX** and **InpY** - position of the panel from the top left corner of the chart in pixels.

### Notes

Before each order the required margin is calculated with OrderCalcMargin and compared with the free margin, so an order that cannot be opened is not sent. Failed requests are written to the Experts log with the description of the trade server return code.

One pip is 10 points on 3 and 5 digit quotes and 1 point on other symbols. Allow algorithmic trading in the terminal before using the buttons. The panel never trades by itself, so it does nothing in the Strategy Tester unless the buttons are pressed in visual mode.
