# RVI_Histogram_Alert

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-28T12:56Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22863
- **Fichiers** : `RVI_Histogram_Alert.mq5`

> Indicator RVI_Histogram provides alerts and sends email and push notifications when the main and signal lines intersect, accompanied by a change in the color of the signal cloud

## Description

Indicator [RVI\_Histogram](/en/code/14934) provides alerts and sends email and push notifications when the main and signal lines intersect, accompanied by a change in the color of the signal cloud.

```
//+-----------------------------------+
//|   INDICATOR INPUT PARAMETERS      |
//+-----------------------------------+
input uint RVIPeriod=14;                       // indicator period
input double HighLevel=+0.3;                   // overbought level
input double LowLevel=-0.3;                    // oversold level
input int Shift=0;                             // Horizontal shift of the indicator in bars
input uint NumberofBar=1;       // Bar number to activate a signal
input bool SoundON=true;        // Enable an alert
input uint NumberofAlerts=2;    // Number of alerts
input bool EMailON=false;       // Enable mailing the signal
input bool PushON=false;        // Enable sending the signal to mobile devices
```

![Fig1. Indicator RVI_Histogram_Alert. Intersection of the main and signal lines](https://c.mql5.com/18/289/picture_1__4.png "Fig1. Indicator RVI_Histogram_Alert. Intersection of the main and signal lines")

Fig1. Indicator RVI\_Histogram\_Alert. Intersection of the main and signal lines

![Fig. 2. RVI_Histogram_Alert. Activating an alert.](https://c.mql5.com/18/289/picture_2__5.png "Fig. 2. RVI_Histogram_Alert. Activating an alert.")

Fig. 2. RVI\_Histogram\_Alert. Activating an alert.
