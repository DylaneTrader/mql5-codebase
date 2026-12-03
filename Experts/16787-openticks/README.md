# OpenTicks

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-19T16:57Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16787
- **Fichiers** : `PartialClosing.mqh`, `OpenTicks.mq5`

> Non-indicator system based on the analysis of the four previous bars. Implemented partial closing.

## Description

**Author of the idea** — [Maksim Zerkalov](/en/users/zerkmax1 "Maksim Zerkalov (zerkmax1)"), **author of the mq5 code** — [barabashkakvn](/en/users/barabashkakvn).

When opening a new bar, the EA analyzes the value of the previous four bars:

if(iHigh(1)>iHigh(2) && iHigh(2)>iHigh(3) &&   
      iHigh(3)>iHigh(4) && iOpen(1)>iOpen(2) &&   
      iOpen(2)>iOpen(3) && iOpen(3)>iOpen(4))  
      BuyOp=true;  
   if(iHigh(1)<iHigh(2) && iHigh(2)<iHigh(3) &&   
      iHigh(3)<iHigh(4) && iOpen(1)<iOpen(2) &&   
      iOpen(2)<iOpen(3) && iOpen(3)<iOpen(4))  
      SellOp=true;

When we have an open position, then the "HalfLots" variable value is checked in the

void TrailingStairs(ulong m\_ticket,ushort trldistance)

trailing block. In other words, the system checks if it is possible to partially close a profitable position. If "HalfLots==true", the position is closed partially:

m\_trade\_partial.PositionClose(m\_position.Ticket(),-1,half\_volume);
