# XFisher_org_v2_Candle_Alerts

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-11-20T12:55Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22905
- **Fichiers** : `SmoothAlgorithms.mqh`, `XFisher_org_v2_Candle_Alerts.mq5`

> XFisher_org_v2_Candle indicator provides alerts, sends email and push notifications at the incoming trading signals. Possible signal options

## Description

[XFisher\_org\_v2\_Candle](/en/code/22849 "i-AnyRangeCldTail_System - indicator for MetaTrader 5") indicator provides alerts, sends email and push notifications at the incoming trading signals. Possible signal options:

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

The indicator uses SmoothAlgorithms.mqh library classes (copy it to <terminal\_data\_folder>\MQL5\Include). The use of the classes was thoroughly described in the article ["Averaging Price Series for Intermediate Calculations Without Using Additional Buffers"](/en/articles/180).

![Fig. 1. XFisher_org_v2_Candle_Alerts indicator Changing the histogram movement direction](https://c.mql5.com/18/289/picture_1__10.png "Fig. 1. XFisher_org_v2_Candle_Alerts indicator Changing the histogram movement direction")

Fig. 1. XFisher\_org\_v2\_Candle\_Alerts indicator. Changing the histogram movement direction

![](https://c.mql5.com/18/289/picture_2__11.png)

Fig. 2. XFisher\_org\_v2\_Candle\_Alerts. Activating an alert
