# Exp_ToCloseProfit

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-02-27T13:19Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1539
- **Fichiers** : `exp_tocloseprofit.mq5`, `tradealgorithms.mqh`

> The Expert Advisor to perform global Take Profit for all open positions.

## Description

The Expert Advisor to perform global Take Profit for all open positions. It closes all positions, if current positions' profit exceeds the maximum fixed level in MaxProfit input parameter of the Expert Advisor.

When the condition of exceeding the specified profit is performed on all open positions, the Expert Advisor saves the information about this fact into terminal global variable and only after that on the basis of this information exits all open positions.

Why so and not directly on the signal? The thing is that the process of closing positions requires several time and that is why it can be interrupted in real life due to any reason. In this situation the Expert Advisor closes positions in any situation by the fact of exceeding the surplus. As all positions are closed, terminal global variable will be deleted!
