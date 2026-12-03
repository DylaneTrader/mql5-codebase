# Currencyprofits_01.1

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-22T16:13Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17641
- **Fichiers** : `Currencyprofits_01_1.mq5`

> Crossing of the two iMAs. Lot calculation based on the risk value as a percentage of margin.

## Description

**Author of the idea** — [John Smith](/en/users/scriptor "John Smith (Scriptor)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

Condition to open Buy: if the value of the first MA is **greater** than the second MA on the first bar, and the current price has broken the **Low** of the last six bars:

```
      //--- Buy
      if(iMAGet(handle_iMA_first,1)>iMAGet(handle_iMA_second,1) &&  
         m_symbol.Bid()<=iLowest(m_symbol.Name(),Period(),MODE_LOW,6,1))
```

Condition to open Buy: if the value of the first MA is **lower** than the second MA on the first bar, and the current price has broken the **High** of the last six bars:

```
      //--- Sell
      if(iMAGet(handle_iMA_first,1)<iMAGet(handle_iMA_second,1) &&  
         m_symbol.Bid()>=iHighest(m_symbol.Name(),Period(),MODE_HIGH,6,1))
```

![Currencyprofits_01.1 tester](https://c.mql5.com/18/280/Currencyprofits_01_1_tester__1.png "Currencyprofits_01.1 tester")
