# Auto ADX

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-07-13T15:53Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21299
- **Fichiers** : `Auto_ADX.mq5`

> An Expert Advisor based on indicator iADX (Average Directional Movement Index, ADX).

## Description

**Idea by**: [Devid](/en/users/hermes9999 "Devid (Hermes9999)").

**MQL5 code by**: [barabashkakvn](/en/users/barabashkakvn).

The EA uses indicator iADX (Average Directional Movement Index, ADX), places Stop Loss and Take Profit, and can enable trailing of your positions. Two main parameters are used: "**ADX Smoothing Period**" and "**ADX Level**".

![Auto ADX (level)](https://c.mql5.com/18/285/Auto_ADX_jlevelm__1.png "Auto ADX (level)")

The resting three parameters:

* **Reverse** - if it is "true", the EA closes a position opposite to the signal.
* **Lots** - defining the lot size manually, the constant lot size
* **Risk** - lot size is calculated dynamically, in risk percents per trade

Upon optimizing for EURUSD,H1 (Attention! The code attached to the CodeBase contains NON-OPTIMIZED parameters!!!)

![Auto ADX](https://c.mql5.com/18/285/Auto_ADX__1.png "Auto ADX")
