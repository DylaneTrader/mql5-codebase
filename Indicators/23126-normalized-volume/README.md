# Normalized_Volume

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:30Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23126
- **Fichiers** : `Normalized_Volume.mq5`

> The Normalized Volume indicator

## Description

Normalized Volume is an indicator showing the normalized volume value. It displays the average volume within the bars range, in the form of a colored histogram with a threshold value.

It has two input parameters:

* **Period** - normalization period
* **Threshold** - threshold level

Calculation:

VolumeNorm = Volume / MA \* 100.0

where:

MA - SMA(Volume, Period)  
Volume - tick volume

* If VolumeNorm is greater than Threshold  
  Histogram bars are colored green.

* Otherwise  
  Histogram bars are colored red.

![](https://c.mql5.com/18/290/Normalized_Volume__1.png)
