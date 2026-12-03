# MA Reverse

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-02T10:00Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17288
- **Fichiers** : `MA_Reverse.mq5`

> Trading by Moving Average. Checking for sufficiency of funds.

## Description

Trading by Moving Average. Checking for sufficiency of funds.

**Author of the idea** is [Konstantin Grand](/en/users/infiniteith "Konstantin Grand (INFINITEITH)"), **author of the MQL5 code** is [barabashkakvn](/en/users/barabashkakvn).   

Operation Principle:

![MA Reverse algo](https://c.mql5.com/18/280/MA_Reverse_algo__1.png "MA Reverse algo")

Performance result on EURUSD, M30 from 2016.05.08 to 2016.12.28:

![MA Reverse tester](https://c.mql5.com/18/280/MA_Reverse_tester__1.png "MA Reverse tester")

Also, before each operation, we should check if we have sufficient funds:

//--- check volume before OrderSend to avoid "not enough money" error (CTrade)  
         double chek\_volime\_lot=m\_trade.CheckVolume(m\_symbol.Name(),1.0,m\_symbol.Bid(),ORDER\_TYPE\_SELL);  
...  
         //--- check volume before OrderSend to avoid "not enough money" error (CTrade)  
         double chek\_volime\_lot=m\_trade.CheckVolume(m\_symbol.Name(),1.0,m\_symbol.Ask(),ORDER\_TYPE\_BUY);

This protection allows avoiding the "not enough money" error.
