# XFisher_org_v1_Alert

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-28T12:55Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22865
- **Fichiers** : `SmoothAlgorithms.mqh`, `XFisher_org_v1_Alert.mq5`

> Indicator XFisher_org_v1 provides alerts and sends email and push notifications when the main and signal lines intersect, accompanied by a change in the color of the signal cloud

## Description

Indicator [XFisher\_org\_v1](/en/code/22819) provides alerts and sends email and push notifications when the main and signal lines intersect, accompanied by a change in the color of the signal cloud.

```
//+----------------------------------------------+
//| Indicator input parameters                   |
//+----------------------------------------------+
input uint FLength=7;                             // depth of averaging
input Smooth_Method MA_SMethod=MODE_JJMA;         // Smoothing method
input uint MA_Length=5;                           // Depth of smoothing                    
input int MA_Phase=15;                            // smoothing parameter,
3//---- for JJMA within the range of -100 ... +100 it influences the quality of the transition process;
//---- for VIDIA it is a CMO period, for AMA it is a slow average period                  
input ENUM_APPLIED_PRICE_ IPC=PRICE_CLOSE_;       // price constant
input int Shift=0;                                // Horizontal shift of the indicator in bars 
input uint NumberofBar=1;       // Bar number to activate a signal
input bool SoundON=true;        // Enable an alert
input uint NumberofAlerts=2;    // Number of alerts
input bool EMailON=false;       // Enable mailing the signal
input bool PushON=false;        // Enable sending the signal to mobile devices
```

The indicator uses the classes of library SmoothAlgorithms.mqh (to be copied to <terminal\_data\_directory>\MQL5\Include). The use of the classes was thoroughly described in article [Averaging Price Series for Intermediate Calculations without Using Additional Buffers](/en/articles/180).

![Fig. 2. XFisher_org_v1_Alert. Activating an alert.](https://c.mql5.com/18/289/picture_1__8.png "Fig. 2. XFisher_org_v1_Alert. Activating an alert.")

Fig1. XFisher\_org\_v1\_Alert. Intersection of the main and signal lines

![Fig. 2. XFisher_org_v1_Alert. Activating an alert.](https://c.mql5.com/18/289/picture_2__9.png "Fig. 2. XFisher_org_v1_Alert. Activating an alert.")

Fig. 2. XFisher\_org\_v1\_Alert. Activating an alert.
