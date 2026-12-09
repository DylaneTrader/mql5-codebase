# Simple Average Volumes

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2022-02-19T02:12Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/37237
- **Fichiers** : `Average_Volume.mq5`

> Calculates the average volume for EA

## Description

This Indicator was done to fulfill the need from EAs to check on Volume increase and decrease in a extremely simple way.  
All it does is calculate the average volume of a certain period of time, in candles.

It works with Tick Volume, as well as real volume.

To have your EA check if the volume has increased, just check if volume from a longer time is smaller than the volume from a shorter time... that's it ! Simple, and makes this data available to MQL5 EAs, as well as FX Dreema EAs.

[![](https://c.mql5.com/18/295/6122345388648__3.png)](https://c.mql5.com/18/295/6122345388648__2.png "https://c.mql5.com/18/101/6122345388648.png")

On the image above, the brokerage firm is only supplying Tick Volume, and therefore, the indicator is printing the pink line, with average tick volume.  
In case the brokerage firm also supplies real volume, the Blue line will represent that volume
