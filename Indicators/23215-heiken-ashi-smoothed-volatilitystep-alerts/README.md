# Heiken_Ashi_Smoothed_VolatilityStep_Alerts

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-01-02T14:35Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23215
- **Fichiers** : `Heiken_Ashi_Smoothed_VolatilityStep_Alerts.mq5`, `SmoothAlgorithms.mqh`

> The Heiken_Ashi_Smoothed_VolatilityStep indicator with the ability to send alerts, emails and push notifications when the indicator breaks through the trigger level specified in the inputs.

## Description

**Original author:**

Eva Ruft

The [Heiken\_Ashi\_Smoothed\_VolatilityStep](/en/code/23205 "i-AnyRangeCldTail_System - an indicator for MetaTrader 5") indicator with the ability to send alerts, emails and push notifications when the indicator breaks through the trigger level specified in the inputs.

**Input parameters for activating signals:**

```
input uint AlertLevel=150;                      // Trigger level
input uint NumberofBar=1;                       // Bar number for the signal
input bool SoundON=true;                        // Enable alerts
input uint NumberofAlerts=2;                    // Number of alerts
input bool EMailON=false;                       // Enable mailing the signal
input bool PushON=false;                        // Enable sending the signal to mobile devices
input color AlertLevelColor=clrMagenta;         // Trigger level color
```

The indicator uses SmoothAlgorithms.mqh library classes (copy it to terminal\_data\_folder\MQL5\Include). The use of the classes was thoroughly described in the article ["Averaging Price Series for Intermediate Calculations Without Using Additional Buffers"](/en/articles/180).

![Fig.1. Heiken_Ashi_Smoothed_VolatilityStep_Alerts. The indicator exceeds the threshold value on the first bar.](https://c.mql5.com/18/290/picture_1__8.png "Fig.1. Heiken_Ashi_Smoothed_VolatilityStep_Alerts. The indicator exceeds the threshold value on the first bar.")

Fig.1. Heiken\_Ashi\_Smoothed\_VolatilityStep\_Alerts. The indicator exceeds the threshold value on the first bar.

![Fig.2. Heiken_Ashi_Smoothed_VolatilityStep_Alerts. Alert.](https://c.mql5.com/18/290/picture_2__3.png "Fig.2. Heiken_Ashi_Smoothed_VolatilityStep_Alerts. Alert.")

Fig.2. Heiken\_Ashi\_Smoothed\_VolatilityStep\_Alerts. Alert.
