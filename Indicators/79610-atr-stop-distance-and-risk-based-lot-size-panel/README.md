# ATR Stop Distance and Risk-Based Lot Size Panel

- **Catégorie** : Indicators
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-11-16T08:14Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79610
- **Fichiers** : `FXEA_ATR_Lot_Panel.mq5`

> Panel that shows the ATR of the last closed bar, a stop-loss distance derived from it, the money at risk for a chosen percentage of the balance and the lot size that matches that risk.

## Description

The indicator shows a small position-size calculator on the chart. It reads the ATR of the last closed bar and shows it in price units and in pips. The suggested stop-loss distance is the ATR multiplied by InpAtrSlMult. The risk amount is InpRiskPercent percent of the account balance in the deposit currency.

The suggested lot is the risk amount divided by the loss of one lot at the suggested stop distance. The loss per lot is calculated from the tick size and the tick value of the symbol, so the result also works for metals, indices and crosses whose quote currency differs from the account currency. The lot is rounded down to the volume step and kept between the minimum and maximum volume of the symbol.

A pip is ten points on 3- and 5-digit quotes and one point on other quotes. Because the lot is never rounded below the minimum volume, the actual risk can be larger than the requested percentage on small accounts. The values are refreshed on every tick and every five seconds by a timer.

The panel size and the offsets are scaled by the screen DPI, and the panel can be placed in any of the four chart corners. The values are informational only. All objects and the ATR handle are released when the indicator is deleted from the chart.

**Input parameters**

* **InpAtrPeriod** - ATR period (default 14).
* **InpRiskPercent** - risk per trade as a percentage of the account balance (default 1.0).
* **InpAtrSlMult** - suggested stop-loss distance as a multiple of the ATR (default 1.5).
* **InpCorner** - chart corner the panel is anchored to (default upper right).
* **InpX** - horizontal offset from the corner in pixels at 96 dpi (default 20).
* **InpY** - vertical offset from the corner in pixels at 96 dpi (default 30).
* **InpFontSize** - font size of all labels (default 10).
* **InpTextColor** - colour of the labels (default WhiteSmoke).
* **InpValueColor** - colour of the values (default Gold).
* **InpBgColor** - panel background colour (default Black).

The indicator only draws objects and has no buffers. It does not place or manage trades.

![](https://c.mql5.com/18/561/atr_lot_panel.png)

ATR stop distance and lot size panel on EURUSD H1
