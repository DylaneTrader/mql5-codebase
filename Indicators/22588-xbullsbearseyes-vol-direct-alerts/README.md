# XBullsBearsEyes_Vol_Direct_Alerts

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-18T19:11Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22588
- **Fichiers** : `SmoothAlgorithms.mqh`, `XBullsBearsEyes_Vol_Direct_Alerts.mq5`

> XBullsBearsEyes_Vol_Direct indicator provides alerts, sends email and push notifications at the incoming trading signals

## Description

[XBullsBearsEyes\_Vol\_Direct](/en/code/22584 "i-AnyRangeCldTail_System - indicator for MetaTrader 5") indicator provides alerts, sends email and push notifications at the incoming trading signals. Possible signal options:

* Zero breakthrough by the histogram;
* Changing the histogram movement direction;
* Overbought or oversold levels breakthrough;
* Exiting overbought or oversold areas.

**Input parameters for activating signals:**

```
input uint NumberofBar=1;          // Number of a bar for delivering a signal
input bool SoundON=true;           // Allow the alert
input uint NumberofAlerts=2;       // Number of alerts
input bool EMailON=false;          // Allow sending signals by email
input bool PushON=false;           // Allow sending signals to a mobile device
```

The indicator uses SmoothAlgorithms.mqh library classes (copy it to <terminal\_data\_folder>\MQL5\Include). The use of the classes was thoroughly described in the article ["Averaging Price Series for Intermediate Calculations Without Using Additional Buffers"](/en/articles/180).

![Fig. 1. XBullsBearsEyes_Vol_Direct_Alerts indicator. Changing the histogram movement direction](https://c.mql5.com/18/288/picture_1__21.png "Fig. 1. XBullsBearsEyes_Vol_Direct_Alerts indicator. Changing the histogram movement direction")

Fig. 1. XBullsBearsEyes\_Vol\_Direct\_Alerts indicator. Changing the histogram movement direction

![Fig. 2. XBullsBearsEyes_Vol_Direct_Alerts. Activating an alert](https://c.mql5.com/18/288/picture_2__23.png "Fig. 2. XBullsBearsEyes_Vol_Direct_Alerts. Activating an alert")

Fig. 2. XBullsBearsEyes\_Vol\_Direct\_Alerts. Activating an alert
