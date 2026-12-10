# OHLC_Volume_Histo

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:30Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23111
- **Fichiers** : `OHLC_Volume_Histo.mq5`

> The OHLC Volume Histogram indicator

## Description

OHLC Volume Histogram displays the difference between two streams of the [OHLC Volume volume indicator](/en/code/23110) as a colored histogram.

There are no input parameters.

Calculation:

Histogram = StreamUP - StreamDN

where:

StreamUP = Volume \* UP\_Coeff / (UP\_Coeff+DN\_Coeff)  
StreamDN = Volume \* DN\_Coeff / (UP\_Coeff+DN\_Coeff)

UP\_Coeff = High-Open  
DN\_Coeff = Close-Low

Volume - tick volume

![](https://c.mql5.com/18/290/OHLC_Volume_Histo__1.png)

Fig.1. OHLC Volume Histogram

![](https://c.mql5.com/18/290/OHLC_Volume_Histo_1__1.png)

Fig. 2. OHLC Volume Histogram + OHLC Volume
