# Phase accumulation adaptive bandpass filter

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-01-08T15:37Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24046
- **Fichiers** : `Bandpass_filter_hpah.mq5`

> Phase accumulation adaptive bandpass filter

## Description

**Theory :**

Short description of bandpass filter by John Ehlers :

> > The objective in cycle mode is to filter out the unwanted components – both low frequency trends and the high frequency noise – and retain only the range of frequencies over the desired swing period . A filter for doing  this  is called a bandpass filter and the range of frequencies passed  is the filter’s bandwidth .

This version is using Hilbert transform phase accumulation for bandpass filter period, hence making it adaptive. The phase accumulation expects you to specify the number of cycles it should fill when looking for current bar period. The cycles can be fractional, hence you are not limited to full cycles

**Usage :**

You can use the color changes as signals

![](https://c.mql5.com/18/291/cb__115.png)
