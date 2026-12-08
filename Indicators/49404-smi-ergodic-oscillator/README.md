# SMI Ergodic Oscillator

- **Catégorie** : Indicators
- **Auteur** : [Artyom Trishkin](https://www.mql5.com/en/users/artmedia70)
- **Publié** : 2025-04-17T08:43Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/49404
- **Fichiers** : `SMIErgodicOscillator.mq5`

> Ergodic oscillator Stochastic Momentum Index (SMI)

## Description

The SMI Ergodic Oscillator indicator displays the difference between the [True Strength Index](/en/code/22783) and its exponentially smoothed signal line.

It has three adjustable parameters:

* **Long Length** - primary smoothing period for TSI calculation
* **Short Length** - secondary smoothing period for TSI calculation.
* **Signal Line Length** - period of signal line smoothing for SMI calculation.

The ergodic oscillator gives the following signals related to the zero level crossing:

* Finding the oscillator line for a long time in the zone below zero and then crossing it from bottom to top indicates the possibility of opening a long position;
* Similarly, when the oscillator is above zero level for a long time and then crosses it from top to bottom, it indicates a favourable moment to open a short position.

![](https://c.mql5.com/18/161/terminal64_vUtlWqGckm.png)
