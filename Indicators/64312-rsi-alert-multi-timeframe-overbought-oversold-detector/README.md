# RSI Alert - Multi Timeframe Overbought/Oversold Detector

- **Catégorie** : Indicators
- **Auteur** : [Duy Van Nguy](https://www.mql5.com/en/users/wazatrader)
- **Publié** : 2025-10-01T04:36Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/64312
- **Fichiers** : `RSI_Alert.mq5`

> A simple yet effective RSI indicator that monitors overbought and oversold conditions on any symbol and timeframe. Sends instant alerts via pop-up and mobile notifications when RSI crosses your defined thresholds.

## Description

**Features:**

* Customizable RSI levels (default: 75 for overbought, 25 for oversold)
* Multi-timeframe support (M1 to MN1)
* Dual alert system: pop-up alerts and push notifications to MT5 mobile app
* Lightweight and efficient - monitors only the chart symbol
* No chart interference - runs silently in the background  
    
   [![](https://c.mql5.com/18/168/111__1.png)](https://c.mql5.com/18/168/111.png "https://c.mql5.com/18/168/111.png")

**Parameters:**

* TimeFrame: Select which timeframe to monitor RSI (default M15)
* RSI\_HIGH: Upper threshold for overbought alert (default 75)
* RSI\_LOW: Lower threshold for oversold alert (default 25)
* UseAlert: Enable/disable pop-up alerts
* UseNotification: Enable/disable mobile push notifications

**Usage:** Attach to any chart and the indicator will alert you when RSI enters extreme zones, helping you catch potential reversal opportunities.
