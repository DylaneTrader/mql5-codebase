# Intraday_Intensity_Open_Form

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:30Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23121
- **Fichiers** : `Intraday_Intensity_Open_Form.mq5`

> The Intraday Intensity Open Form indicator

## Description

The Intraday Intensity Open Form indicator.

There are no input parameters.

Calculation:

Intensity = PrevIntensity + (2.0 \* Close - High - Low) / Vol

where:

Vol = (High - Low) \* Volume  
Volume - tick volume

![](https://c.mql5.com/18/290/Intraday_Intensity_Open_Form__1.png)
