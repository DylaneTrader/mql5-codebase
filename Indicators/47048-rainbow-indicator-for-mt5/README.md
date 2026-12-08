# Rainbow indicator for mt5

- **Catégorie** : Indicators
- **Auteur** : [Peter Mueller](https://www.mql5.com/en/users/mullerp04)
- **Publié** : 2023-10-31T11:45Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/47048
- **Fichiers** : `Rainbow.mq5`

> This is an indicator with a rainbow-like display, both for trend or pullback prediction.

## Description

There are 2 input parameters:

1. AtrMultiplier: The lines will have this\* the current Atr value distance from the moving averages.
2. Period: High and Low moving average, Atr period.

The basic idea is to have 6 lines: upper will be 2\*atrmultiplier\*atr +HighMA, second then atrmultiplier\*atr + HighMA... Very easy to understand,

[![Indicator picture](https://c.mql5.com/18/165/Rainbow__4.png "Indicator picture")](https://c.mql5.com/18/165/Rainbow__3.png "https://c.mql5.com/18/152/Rainbow__3.png")
