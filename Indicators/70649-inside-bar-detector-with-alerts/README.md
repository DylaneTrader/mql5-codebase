# Inside Bar Detector with Alerts

- **Catégorie** : Indicators
- **Auteur** : [Ezequiel Henrique Melo Do Nascimento](https://www.mql5.com/en/users/ezhenrique)
- **Publié** : 2026-03-16T16:08Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/70649
- **Fichiers** : `InsideBarAlerts.mq5`

> Highlights Inside Bar candlestick patterns on the chart and provides optional popup and push alerts when a new pattern is detected.

## Description

### **Description:**

This indicator detects Inside Bar candlestick patterns on the chart and highlights them by coloring the candle. An Inside Bar occurs when the current candle’s high and low are fully contained within the range of the previous candle, indicating a period of market consolidation that may precede a breakout.

When a new Inside Bar is detected on the most recently closed candle, the indicator can optionally trigger popup alerts and push notifications to inform the trader in real time.

**External Inputs:**

* InsideBarColor : Color used to highlight Inside Bar candles.
* FireAlerts : Enables or disables alerts when an Inside Bar is detected.
* EnablePushNotification : Sends a push notification to the MetaTrader mobile application.
* EnablePopupAlert : Displays a popup alert in the MetaTrader terminal.

**Illustration:**

![Inside Bar Indicator - Visual chart example](https://c.mql5.com/18/177/inside_bar_preview.png "Inside Bar Indicator - Visual chart example")
