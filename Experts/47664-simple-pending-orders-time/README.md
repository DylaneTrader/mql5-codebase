# Simple_Pending_Orders_Time

- **Catégorie** : Experts
- **Auteur** : [MrBrooklin](https://www.mql5.com/en/users/mrbrooklin)
- **Publié** : 2025-12-24T13:42Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/47664
- **Fichiers** : `Simple_Pending_Orders_Time.mq5`

> The Expert Advisor works with pending orders Buy Stop and Sell Stop according to the time specified in its input parameters.

## Description

The Expert Advisor was created to test the profitability of the [strategy](/ru/forum/458763) described by one of the Forum members.

**SPECIAL ATTENTION!!!**

This Expert Advisor is not created to evaluate the quality of the code and programming style, but only to test the strategy!!!!

The essence of the algorithm of the Expert Advisor:

1. At 15:00 Moscow time, automatically set pending orders Buy Stop and Sell Stop at a distance of 100 points (five digits) from the current price.
2. For each pending order Stop Loss levels of 200 pips (five digits) are set at once. TakeProfit is not used.
3. When one of two pending orders triggers, the second pending order is not deleted yet.
4. If both pending orders have not triggered, the second pending order will be deleted at 16:00 Moscow time. 00 min. Moscow time they are  deleted.
5. If one or two pending orders worked, the open or open orders will be deleted at 16:00 Moscow time. 00 min. the open or open positions are closed regardless of their current profit or loss.
