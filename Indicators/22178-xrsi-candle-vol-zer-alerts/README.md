# XRSI_Candle_Vol_Zer_Alerts

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-10-25T18:36Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22178
- **Fichiers** : `SmoothAlgorithms.mqh`, `XRSI_Candle_Vol_Zer_Alerts.mq5`

> XRSI_Candle_Vol_Zer indicator provides alerts, sends email and push notifications at the incoming trading signals

## Description

[XRSI\_Candle\_Vol\_Zer](/en/code/21955 "i-AnyRangeCldTail_System - indicator for MetaTrader 5") indicator provides alerts, sends email and push notifications at the incoming trading signals. Possible signal options:

* Zero breakthrough;
* Changing candle movement direction;
* Overbought/oversold level breakthrough;
* Exiting overbought/oversold area.

**Input parameters for activating signals:**

```
input uint NumberofBar=1;          // Bar number for the signal activation
input bool SoundON=true;           // Enable alerts
input uint NumberofAlerts=2;       // Number of alerts
input bool EMailON=false;          // Enable mailing the signal
input bool PushON=false;           // Enable sending the signal to mobile devices
```

The indicator uses SmoothAlgorithms.mqh library classes (copy it to <terminal\_data\_folder>\MQL5\Include). The use of the classes was thoroughly described in the article ["Averaging Price Series for Intermediate Calculations Without Using Additional Buffers"](/en/articles/180).

![Fig. 1. XRSI_Candle_Vol_Zer_Alerts. Changing candle movement direction.](https://c.mql5.com/18/287/picture_1__13.png "Fig. 1. XRSI_Candle_Vol_Zer_Alerts. Changing candle movement direction.")

Fig. 1. XRSI\_Candle\_Vol\_Zer\_Alerts. Changing candle movement direction

![Fig. 2. iXRSI_Candle_Vol_Zer_Alerts. Activating an alert](https://c.mql5.com/18/287/picture_2__1.png "Fig. 2. iXRSI_Candle_Vol_Zer_Alerts. Activating an alert")

Fig. 2. XRSI\_Candle\_Vol\_Zer\_Alerts. Activating an alert
