# SendClose

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-02T09:50Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17227
- **Fichiers** : `SendClose.mq5`

> The Expert Advisor opens or closes positions at the intersection of lines.

## Description

The Expert Advisor opens or closes positions at the intersection of lines.

**Author of the idea** — [Vladimir Khlystov](/en/users/cmillion "Vladimir Khlystov (cmillion)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

The EA draws 4 lines: "LINE BUY", "LINE SELL" and two "CLOSE" lines. 

Your task is to move the lines to positions where you intend to perform a specific action to a position. I.e. Вuy, Sell, Close.

Positions are opened or closed when the Ask is above the corresponding line and Bid is below. I.e. when the price crosses one of the four lines.

[![](https://c.mql5.com/18/280/sendcloseorder_3_small__1.gif)](https://c.mql5.com/18/280/sendcloseorder_3__1.gif "https://c.mql5.com/18/56/sendcloseorder_3.gif")

The figure shows an example of trading.

The number of lines can be reduced using the variables:

**DRAW\_SELL** — draw the Sell line  
**DRAW\_BUY** — draw the Buy line  
**DRAW\_CLOSE1** — draw the Close1 line  
**DRAW\_CLOSE2** — draw the Close2 line

Additional external variables **lot** — lot size and **order** — maximum number of orders. CLOSE lines can be used as a trailing stop when placed at a certain angle.
