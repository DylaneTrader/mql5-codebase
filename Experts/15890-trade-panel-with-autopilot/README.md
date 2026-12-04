# Trade panel with autopilot

- **Catégorie** : Experts
- **Auteur** : [Sergey Pavlov](https://www.mql5.com/en/users/dc2008)
- **Publié** : 2016-10-10T14:42Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15890
- **Fichiers** : `ClassRow.mqh`, `ClassUnit.mqh`, `ClassWin.mqh`, `Trade_panel_with_autopilot.mq5`

> An example of creating a trade panel using the MasterWindows library.

## Description

The trade panel for manual and automated trading demonstrates the possibilities of the [MasterWindows](/en/code/15059) library. The panel code has been automatically generated using the environment for visual design of interface windows [MasterWindows for MQL5](/en/market/product/15239).

By analyzing the price databases of the [ENUM\_APPLIED\_PRICE](/en/docs/constants/indicatorconstants/prices#enum_applied_price_enum) type, you can make an assumption about the future price movement. The probability of such movement is shown as a scale and in terms of percentage. The functionality of the trade panel allows sending requests for the broker to execute trading operations. Market orders are used in this example. You can additionally reduce or increase the volume of positions, close positions, enable/disable placing **Stop Loss** and enable **autopilot**.

**Autopilot** means automated trading based on the signals of the panel. The mode can be activated by pressing the appropriate button.

**Input data:**

```
input bool     inp_on_trade=false;  // Autopilot (On/Off)
input double   inp_open=85;         // Threshold values for the opening position
input double   inp_close=55;        // Threshold values for the closing position
input double   inp_lot_fix=0.01;    // lot fixed
input double   inp_lot_perc=0.01;   // lot as a percentage of equity
input bool     inp_on_lot=false;    // if "false" to % of the equity
input bool     inp_on_SL=false;     // Stop loss (On/Off)
```

![Fig. 1. Appearance of the trade panel.](https://c.mql5.com/18/192/tpa1__1.png "Fig. 1. Appearance of the trade panel.")

Fig. 1. Appearance of the trade panel.

**Recommendations:**

* The [MasterWindows](/en/code/15059) library should be added to the \MQL5\Include\ folder. The library provides adequate operation of the interface windows you create.
* For a better display of created interface windows, use graphical schemes with a black background.
* This is a demo panel (a joke program) and is not intended for live accounts. However, you can modify or replace the **BUYorSELL()** signal generation function in accordance with your trading system, add position support function, and try to use it on a live account.
