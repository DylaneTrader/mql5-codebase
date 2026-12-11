# Volatility2Step_Alerts

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-11-20T12:51Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22968
- **Fichiers** : `Volatility2Step_Alerts.mq5`

> Volatility2Step indicator provides alerts, sends email and push notifications when the indicator breaks through the trigger level specified in the inputs.

## Description

[Volatility2Step](/en/code/22963 "i-AnyRangeCldTail_System - indicator for MetaTrader 5") indicator provides alerts, sends email and push notifications when the indicator breaks through the trigger level specified in the inputs.

**Input parameters for activating signals:**

```
input uint AlertLevel=150;                      // Trigger level
input uint NumberofBar=1;                       // Bar number for the signal
input bool SoundON=true;                        // Enable alerts
input uint NumberofAlerts=2;                    // Number of alerts
input bool EMailON=false;                       // Enable mailing the signal
input bool PushON=false;                        // Enable sending the signal to mobile devices
input color AlertLevelColor=clrMediumSeaGreen;  // trigger level color
```

![Fig. 1. Volatility2Step_Alerts. The indicator exceeds the threshold value on a zero bar](https://c.mql5.com/18/289/picture_1__14.png "Fig. 1. Volatility2Step_Alerts. The indicator exceeds the threshold value on a zero bar")

Fig. 1. Volatility2Step\_Alerts. The indicator exceeds the threshold value on a zero bar

![Fig. 2. Volatility2Step_Alerts. Activating an alert](https://c.mql5.com/18/289/picture_2__19.png "Fig. 2. Volatility2Step_Alerts. Activating an alert")

Fig. 2. Volatility2Step\_Alerts. Activating an alert
