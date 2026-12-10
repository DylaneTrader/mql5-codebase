# XXDPO_Candle_Alerts

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-02-07T09:01Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23549
- **Fichiers** : `SmoothAlgorithms.mqh`, `XXDPO_Candle_Alerts.mq5`

> Indicator XXDPO_Candle can provide alerts and send email and push notifications when trading signals occur. Possible signal options

## Description

Indicator [XXDPO\_Candle](/en/code/23490 "i-AnyRangeCldTail_System is an indicator for MetaTrader 5") can provide alerts and send email and push notifications when trading signals occur. Possible signal options:

* Zero breakthrough by the candle;
* Changing candle movement direction;
* Overbought or oversold levels breakthrough;
* Exiting overbought or oversold areas.

**Input parameters for activating signals:**

```
input uint NumberofBar=1;          // Bar number for the signal activation
input bool SoundON=true;           // Enable alerts
input uint NumberofAlerts=2;       // Number of alerts
input bool EMailON=false;          // Enable mailing the signal
input bool PushON=false;           // Enable sending the signal to mobile devices
```

In this version of the indicator, the support/resistance levels have been added, as well as displaying in lighter colors the moments where the candles reach the overbought and oversold areas. It should be taken into consideration that this indicator is not normalized and the values of the support and resistance levels should be chosen for each timeframe individually! The higher the indicator's timeframe is, the higher the values of those levels must be in absolute terms.

```
input double HighLevel=+0.6;                      // overbought level
input double LowLevel=-0.6;                       // oversold level
```

The indicator uses SmoothAlgorithms.mqh library classes (copy it to <terminal\_data\_folder>\MQL5\Include). The use of the classes was described in detail in the article ["Averaging Price Series for Intermediate Calculations Without Using Additional Buffers"](/en/articles/180).

![Fig. 1. Indicator XXDPO_Candle_Alerts. Changing the histogram movement direction](https://c.mql5.com/18/291/picture_1__2.png "Fig. 1. Indicator XXDPO_Candle_Alerts. Changing the histogram movement direction")

Fig. 1. Indicator XXDPO\_Candle\_Alerts. Changing the histogram movement direction

![Fig. 2. XXDPO_Candle_Alerts. Activating an alert.](https://c.mql5.com/18/291/picture_2__2.png "Fig. 2. XXDPO_Candle_Alerts. Activating an alert.")

Fig. 2. XXDPO\_Candle\_Alerts. Activating an alert.
