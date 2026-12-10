# RSI_Rendiment

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-02-07T09:00Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23539
- **Fichiers** : `RSI_Rendiment.mq5`

> Indicator RSI Rendiment

## Description

Oscillating indicator RSI Rendiment is a logarithmic RSI.

It has six adjustable parameters:

* **RSI period** - RSI calculation period
* **Normalized** - use normalizing (Yes/No)
* **Normalization range** - range of normalization
* **Rendiment X** - logarithm multiplier
* **Overbought** - overbought level
* **Oversold** - oversold level

Calculations:

RRSI = (RSI + Rendiment) / 2.0

where:

Rendiment = Rendiment X \* LOG(Close/CloseRange)   
  
Close = current Close price  
CloseRange = Close price **Normalization range** bars ago

LOG - natural logarithm

Normalization reduces the calculated data of Rendiment to the RSI oscillator range:

NormRendiment = ((Rendiment - Min) / (Max - Min)) \* 100.0

Max, Min - maximum and minimum values of Rendiment within the Normalization range

![](https://c.mql5.com/18/291/RSI_Rendiment__1.png)

Fig. 1. Normalized RSI Rendiment

![](https://c.mql5.com/18/291/RSI_Rendiment_not__1.png)

Fig. 2. Non-nomalized RSI Rendiment
