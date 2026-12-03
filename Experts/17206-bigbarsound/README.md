# BigBarSound

- **Catégorie** : Experts
- **Auteur** : [Alexey Volchanskiy](https://www.mql5.com/en/users/vdev)
- **Publié** : 2017-03-02T09:49Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17206
- **Fichiers** : `BigBarSound.mq5`

> The Expert Advisor plays sound alerts when candlestick size exceeds a certain value.

## Description

The Expert Advisor plays a sound when candlestick size exceeds a certain value.

The size can be considered as Ask - Open (current price - candlestick open price) or as High - Low, the calculation mode is selected in the settings. It works on any timeframe and symbol.

You can set timeframe irrespective of the current chart timeframe. Current — means current timeframe.

Parameters:

* TimeFrame — choose timeframe.
* BarPoint — bar size in points.
* SP — bar size measuring type.
* WavFile — the name of the sound file.
* ShowAlert — show an additional pop-up alert or not.
