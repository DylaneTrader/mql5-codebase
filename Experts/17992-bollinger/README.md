# Bollinger

- **Catégorie** : Experts
- **Auteur** : [Sergey Pavlov](https://www.mql5.com/en/users/dc2008)
- **Publié** : 2017-05-29T13:58Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17992
- **Fichiers** : `bollinger.mq5`

> The Expert Advisor trades inside a channel, reversing positions at the channel borders.

## Description

The strategy is based on the [iBands](/en/docs/indicators/ibands "Bollinger Bands®") indicator.

When the price breaks through the channel, a position is opened in the direction opposite to the price movement. If the price breaks through the upper channel border upwards, a Sell position is opened. If lower border is broken downwards, a Buy position is opened.

![Fig. 1. Trading results for 2016-2017.](https://c.mql5.com/18/193/TesterGraphReport__1.png "Fig. 1. Trading results for 2016-2017.")

Fig. 1. Trading results for 2016-2017.
