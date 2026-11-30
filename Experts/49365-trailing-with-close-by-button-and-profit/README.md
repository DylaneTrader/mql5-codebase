# Trailing with Close by Button and Profit

- **Catégorie** : Experts
- **Auteur** : [Gusti Risyadi Noor](https://www.mql5.com/en/users/risyadi)
- **Publié** : 2024-04-20T23:56Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/49365
- **Fichiers** : `Trailing_Only_with_Close_All_Button_v2_1.mq5`

> This EA help you for Auto set the TP & SL by default parameter, Auto trailing stop & step for any order that you place from any device, Easy way to close all orders with 5 Button "Close All", "Close Profit", "Close Lose", "Close BUY", "Close SELL", Auto close all orders by profit or lose treshold value

## Description

**all orders  This EA is modification of this [old EA](/en/code/38003)**

**How to use :**

1. Add this EA for any symbol

2. Set the variable value that you need to TP, SL, Trailing, Closing, Treshold of Profit or Loses for the orders

3. This EA not based for specific Magic Number, then if you place the order on Mobile Device the order will be modify (SL,TP & Trailing) by EA

Modification features is :

1. Separate with 5 Buttons

[![](https://c.mql5.com/18/166/Screenshot_2025-08-18_230427__1.png)](https://c.mql5.com/18/166/Screenshot_2025-08-18_230427.png "https://c.mql5.com/18/166/Screenshot_2025-08-18_230427.png")

2. Auto close All Orders if reach the profit  according with value of parameter : "CLOSE IF PROFIT-xxxx" (Fill with 0 if you don't use it)

--> Fill **100.0** will auto close all orders when profit reach $100

--> Fill 0.0 will non activated this function

3. Auto close All Orders if reach the loss  according with value of parameter : "CLOSE IF LOSS-xxxx" (Fill with 0 if you don't use it)

--> Fill **-70.0** will auto close all orders when loss reach -$70

--> Fill 0.0 will non activated this function

![](https://c.mql5.com/18/166/6345251672041.png)

Have a nice trade....

***Update History:***

- Add button Close BUY

- Add button Close SELL

- Remove not used parameter "**Lots**"
