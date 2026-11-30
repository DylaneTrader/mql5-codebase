# OnTester Commission Calculator

- **Catégorie** : Experts
- **Auteur** : [Dark Ryd3r](https://www.mql5.com/en/users/darkryd3r)
- **Publié** : 2021-06-30T05:21Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/35461
- **Fichiers** : `Commission_Calculator.mq5`

> Calculates Brokerage, Commission or Slippage based on the Input on the strategy Tester

## Description

**Update :**  *Now it also calculates the commission on "end of test" result on Tester*

[![](https://c.mql5.com/18/294/4762831643683__3.png)](https://c.mql5.com/18/294/4762831643683__2.png "https://c.mql5.com/18/98/4762831643683.png")

I was testing my Expert Advisor while i found that i have to calculate commission charged by my broker as well otherwise the profit shown by strategy could not be true, So i tried to use in built commission feature on Metatrader5 but this did not work!

[https://www.mql5.com/en/forum/372056](/en/forum/372056)

So i decided to code this feature externally.

This code can be used in your own expert advisor to calculate the commission (you may need to know programming)

This EA works for testing Market Order, Limit Order, Stop Limit Order and Stop Market Order and same can be selected from SelectMode Input

Fee in percentage can be added. Like my broker charges 0.04% commission so i added there

After adding Entry, SL and TP you can run this EA on strategy tester

[![](https://c.mql5.com/18/294/2593136019336__3.png)](https://c.mql5.com/18/294/2593136019336__2.png "https://c.mql5.com/18/98/2593136019336.png")

[![](https://c.mql5.com/18/294/5680721602631__3.png)](https://c.mql5.com/18/294/5680721602631__2.png "https://c.mql5.com/18/98/5680721602631.png")

On testing you can see i have total 4 deals executed

[![](https://c.mql5.com/18/294/1659965762852__3.png)](https://c.mql5.com/18/294/1659965762852__2.png "https://c.mql5.com/18/98/1659965762852.png")

For each deal, the commission should be calculated that is set on input : 0.04%

Lets test in on excel

![](https://c.mql5.com/18/294/4142216678492__1.png)

As you can see for 0.1 qty its 1.2546 for Limit Buy Order and 1.284 for Take Profit Order

so summing up 1.2546 + 1.284 = 2.5386

and total trades are 2

so 2.5386 \*2 = 5.0772

so at the end of Strategy Tester Report in Journal Tab, the Total Commission is Printed

[![](https://c.mql5.com/18/294/445923205590__3.png)](https://c.mql5.com/18/294/445923205590__2.png "https://c.mql5.com/18/98/445923205590.png")

I hope this calculation method will help you testing your EA with more accurate profit when it excludes commissions which your broker charges
