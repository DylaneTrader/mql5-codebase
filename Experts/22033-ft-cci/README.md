# FT_CCI

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T15:44Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22033
- **Fichiers** : `FT_CCI.mq5`

> The Expert Advisor based on iCCI (Commodity Channel Index, CCI) indicator.

## Description

**The author of the idea** - [Yuri](/en/users/fortrader.ru "Yuri (fortrader.ru)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The EA opens/closes positions only when a new bar appears. Positions are not accompanied by stop loss (**Stop Loss**) and take profit (**Take Profit**), there is no position trailing.

BUY open condition: CCI indicator exceeds **CCI up level**. SELL open condition: CCI indicator is less than **CCI down level.**

Sample test on M15:

![FT_CCI EURUSD](https://c.mql5.com/18/287/FT_CCI_EURUSD__1.png "FT_CCI EURUSD")

![FT_CCI USDJPY](https://c.mql5.com/18/287/FT_CCI_USDJPY__1.png "FT_CCI USDJPY")
