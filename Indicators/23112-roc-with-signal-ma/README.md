# ROC_with_Signal_MA

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:30Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23112
- **Fichiers** : `ROC_with_Signal_MA.mq5`

> The ROC indicator with signal Moving Average

## Description

ROC with signal Moving Average oscillator indicator displays the Rate of Price Change and a signal line, which is calculated as a moving average of ROC data.

It has three input parameters:

* **ROC period** - ROC calculation period
* **Signal MA period** - signal MA calculation period
* **Signal MA method** - signal MA calculation method

Calculation:

ROC = 100.0 \* (Close - CloseP) / CloseP  
Signal = MA(ROC, Signal MA period, Signal MA method)

where:

CloseP = Close price as of ROC period bars ago

![](https://c.mql5.com/18/290/ROC_with_Signal_MA__1.png)
