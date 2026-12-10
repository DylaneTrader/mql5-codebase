# OHLC_Volume

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:30Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23110
- **Fichiers** : `OHLC_Volume.mq5`

> The OHLC Volume indicator

## Description

The OHLC Volume indicator divides volumes into two threads in accordance with Open/High/Low/Close of each bar.

There are no input parameters.

Calculation:

StreamUP = Volume \* UP\_Coeff / (UP\_Coeff+DN\_Coeff)  
StreamDN = Volume \* DN\_Coeff / (UP\_Coeff+DN\_Coeff)

where:

UP\_Coeff = High-Open  
DN\_Coeff = Close-Low

Volume - tick volume

![](https://c.mql5.com/18/290/OHLC_Volume__1.png)
