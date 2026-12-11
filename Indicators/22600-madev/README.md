# MaDev

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:11Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22600
- **Fichiers** : `MaDev.mq5`

> Deviation from MA indicator

## Description

Deviation from MA displays values of maximum deviation between MA and the price.  
Frames are used to detect maximum values (as when searching for fractals). Signal pointers are set to maximum deviation within a frame.

It has four inputs:

* **Period** - МА calculation period
* **Method** - МА calculation method
* **Applied price** - МА calculation price
* **Frames** - size of one frame, within which the search for a maximum deviation is performed

![](https://c.mql5.com/18/288/MaDev__1.png)
