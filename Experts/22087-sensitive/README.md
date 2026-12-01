# Sensitive

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T15:30Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22087
- **Fichiers** : `Sensitive.mq5`

> The Expert Advisor based on iMACD(). Displaying MACD values via Point().

## Description

**The author of the idea** - [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The EA checks entry opportunities only when a new bar appears, while trailing works on each tick. When checking a signal, there is another verification apart from comparing the values of the main and signal line on the current and previous bar: the main line value is converted into points and compared to the **MACD open level** parameter. When a BUY open signal arrives, close SELL positions, and vice versa.

**Open signals**

BUY:

```
   bool open_buy_signal=(main[0]<0 && main[0]>signal[0] && main[1]<signal[1] &&  
                          MathAbs(main[0])>(MACDOpenLevel*m_symbol.Point()));
```

SELL:

```
   bool open_sell_signal=(main[0]>0 && main[0]<signal[0] && main[1]>signal[1] && 
                          MathAbs(main[0])>(MACDOpenLevel*m_symbol.Point()));
```

EURUSD, M15

![Sensitive EURUSD](https://c.mql5.com/18/287/Sensitive_EURUSD__1.png "Sensitive EURUSD")

USDJPY, M15:

![Sensitive USDJPY](https://c.mql5.com/18/287/Sensitive_USDJPY__1.png "Sensitive USDJPY")
