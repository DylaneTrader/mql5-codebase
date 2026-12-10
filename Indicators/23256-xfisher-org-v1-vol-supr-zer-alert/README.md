# XFisher_org_v1_Vol_Supr_Zer_Alert

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-01-02T14:39Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23256
- **Fichiers** : `SmoothAlgorithms.mqh`, `XFisher_org_v1_Vol_Supr_Zer_Alerts.mq5`

> Brief Description

## Description

The [XFisher\_org\_v1\_Vol\_Supr\_Zer](/en/code/23228 "i-AnyRangeCldTail_System - an indicator for MetaTrader 5") indicator with the ability to send alerts, emails and push notifications when trading signals emerge. Possible signal options:

* The main indicator line breaks though zero;
* The color of the signal cloud changes (the indicator trend direction changes);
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

The indicator uses SmoothAlgorithms.mqh library classes (copy it to terminal\_data\_folder\MQL5\Include). The use of the classes was thoroughly described in the article ["Averaging Price Series for Intermediate Calculations Without Using Additional Buffers"](/en/articles/180).

![Fig.1. XFisher_org_v1_Vol_Supr_Zer_Alert. The color of the signal cloud changes at the first bar.](https://c.mql5.com/18/290/picture_1__12.png "Fig.1. XFisher_org_v1_Vol_Supr_Zer_Alert. The color of the signal cloud changes at the first bar.")

Fig.1. XFisher\_org\_v1\_Vol\_Supr\_Zer\_Alert. The color of the signal cloud changes at the first bar.

![Fig.2. XFisher_org_v1_Vol_Supr_Zer_Alert. Alert.](https://c.mql5.com/18/290/picture_2__5.png "Fig.2. XFisher_org_v1_Vol_Supr_Zer_Alert. Alert.")

Fig.2. XFisher\_org\_v1\_Vol\_Supr\_Zer\_Alert. Alert.
