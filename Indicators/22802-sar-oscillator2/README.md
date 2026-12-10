# SAR_Oscillator2

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T12:58Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22802
- **Fichiers** : `SAR_Oscillator2.mq5`

> SAR Oscillator 2 indicator

## Description

SAR Oscillator 2 is a second version of [SAR Oscillator](/en/code/21329).

It has two adjustable parameters:

* **SAR step** - Parabolic SAR step
* **SAR maximum** - Parabolic SAR maximum

Calculations:

OscSAR = SAR - Сlose

where

SAR - Parabolic SAR(SAR step, SAR maximum)

**The histogram values above zero are bearish:**

* When the histogram bar values rise, this indicates a fast downward movement, and the histogram bars are colored in orange.
* When the histogram bar values fall, this indicates a downward movement stop or a correction, and the histogram bars are colored in light-orange.

**The histogram values below zero are bullish:**

* When the histogram bar values fall, this indicates a fast upward movement, and the histogram bars are colored in blue.
* When the histogram bar values rise, this indicates an upward movement stop or a correction, and the histogram bars are colored in light-blue.

![](https://c.mql5.com/18/289/SAR_Oscillator2__1.png)
