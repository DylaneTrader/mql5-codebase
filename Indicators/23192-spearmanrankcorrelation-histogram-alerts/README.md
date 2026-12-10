# SpearmanRankCorrelation_Histogram_Alerts

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-01-02T14:34Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23192
- **Fichiers** : `SmoothAlgorithms.mqh`, `SpearmanRankCorrelation_Histogram_Alerts.mq5`

> The SpearmanRankCorrelation_Histogram indicator with the ability to send alerts, emails and push notifications when trading signals emerge

## Description

The [SpearmanRankCorrelation\_Histogram](/en/code/23101 "i-AnyRangeCldTail_System - an indicator for MetaTrader 5") indicator with the ability to send alerts, emails and push notifications when trading signals emerge. Possible signal options:

* Zero breakthrough by the histogram;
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

![Fig.1. SpearmanRankCorrelation_Histogram_Alerts. Zero breakout on the first bar.](https://c.mql5.com/18/194/picture_1__5.png "Fig.1. SpearmanRankCorrelation_Histogram_Alerts. Zero breakout on the first bar.")

Fig.1. SpearmanRankCorrelation\_Histogram\_Alerts. Zero breakout on the first bar.

![Fig.2. SpearmanRankCorrelation_Histogram_Alerts. Alert.](https://c.mql5.com/18/194/picture_2__5.png "Fig.2. SpearmanRankCorrelation_Histogram_Alerts. Alert.")

Fig.2. SpearmanRankCorrelation\_Histogram\_Alerts. Alert.
