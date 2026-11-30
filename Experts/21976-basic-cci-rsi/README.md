# Basic CCI RSI

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T15:55Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21976
- **Fichiers** : `Basic_CCI_RSI.mq5`

> The trading strategy based on two oscillators: iCCI (Commodity Channel Index, CCI) and iRSI (Relative Strength Index, RSI).

## Description

**The author of the idea**: [Inovance](/en/users/inovance "Inovance (Inovance)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

The EA checks trading signals when a new bar appears:

* BUY:

+ RSI > **RSI Level Up**
+ CCI > **CCI Level Up**

* SELL:

+ RSI < **RSI Level Down**
+ CCI < **CCI Level Down**

If both signals (from RSI and CCI) are "true", then the signal is considered to be present and a position with the **Lots** volume is opened. **Stop Loss**, **Take Profit** and **Trailing Stop** can be disabled by setting the appropriate parameter to "0.0".

EURUSD, M15. Test result (optimization was performed from 2018.05 to 2018.08 - this part of the optimization is marked in the figure)

![Basic CCI RSI](https://c.mql5.com/18/287/Basic_CCI_RSI__1.png "Basic CCI RSI")
