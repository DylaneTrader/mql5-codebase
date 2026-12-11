# SR-RateIndicator_Alert

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-11-20T12:45Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23098
- **Fichiers** : `OneSideGaussian.mqh`, `SR-RateIndicator_Alert.mq5`

> SR-RateIndicator indicator provides alerts, sends email and push notifications when overbought/oversold levels are broken through by the histogram.

## Description

[SR-RateIndicator](/en/code/1522) indicator provides alerts, sends email and push notifications when overbought/oversold levels are broken through by the histogram.

**Input parameters for activating signals:**

```
input uint NumberofBar=1;          // Bar number for the signal activation
input bool SoundON=true;           // Enable alerts
input uint NumberofAlerts=2;       // Number of alerts
input bool EMailON=false;          // Enable mailing the signal
input bool PushON=false;           // Enable sending the signal to mobile devices
```

The indicator uses the **OneSideGaussian.mqh** Gaussian algorithms library (should be copied to the **terminal\_data\_folder\MQL5\Include**).

![Fig. 1. SR-RateIndicator_Alert indicator. The histogram breaks through the overbought level on a zero bar](https://c.mql5.com/18/290/picture_1__2.png "Fig. 1. SR-RateIndicator_Alert indicator. The histogram breaks through the overbought level on a zero bar")

Fig. 1. SR-RateIndicator\_Alert indicator. The histogram breaks through the overbought level on a zero bar

![Fig. 2. SR-RateIndicator_Alert. Activating an alert](https://c.mql5.com/18/290/picture_2__1.png "Fig. 2. SR-RateIndicator_Alert. Activating an alert")

Fig. 2. SR-RateIndicator\_Alert. Activating an alert
