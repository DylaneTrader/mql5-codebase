# MaDevOsc

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:10Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22601
- **Fichiers** : `MaDevOsc.mq5`

> Deviation from MA oscillator indicator

## Description

Like [Deviation from MA](/en/code/22600), the indicator  displays values of maximum deviation between MA and the price. However, unlike [Deviation from MA](/en/code/22600),  it uses a colored histogram in a separate window.  
Frames are used to detect maximum values (as when searching for fractals). 

It has four inputs:

* **Period** - МА calculation period
* **Method** - МА calculation method
* **Applied price** - МА calculation price
* **Frames** - size of one frame, within which the search for a maximum deviation is performed

Detected maximum deviations within a frame are marked with colored histogram columns:

* maximum deviation downwards from МА is marked in blue
* maximum deviation upwards from МА is marked in red.

![](https://c.mql5.com/18/289/MaDevOsc.png)

Fig. 1. Deviation from MA oscillator

![](https://c.mql5.com/18/289/MaDevOsc_md__1.png)

Fig. 2. Deviation from MA oscillator + Deviation from MA
