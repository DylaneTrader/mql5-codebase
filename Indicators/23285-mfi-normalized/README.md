# MFI_normalized

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:40Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23285
- **Fichiers** : `MFI_normalized.mq5`

> The MFI normalized indicator

## Description

John Bollinger MFI Money Flow Index), normalized.

Bollinger Bands are used for calculating overbought/oversold zones.

There are four input parameters:

* **MFI period** - MFI calculation period
* **MFI applied volume** - volume used for MFI calculation
* **BB period** - Bollinger Bands calculation period
* **BB deviation** - Bollinger Bands deviation

Calculation:

NormMFI = (MFI-BL) / (TL-BL)

where:

TL = BBands(MFI, BB period, BB deviation, UPPER\_BAND)  
BL = BBands(MFI, BB period, BB deviation, LOWER\_BAND)

MFI - Money Flow Index(MFI period, MFI applied volume)  
BBands - UPPER\_BAND and LOWER\_BAND of Bollinger Bands

![](https://c.mql5.com/18/290/MFI_normalized__1.png)

Fig.1. MFI normalized

![](https://c.mql5.com/18/290/MFI_normalized_mfi__1.png)

Fig.2. MFI normalized + MFI
