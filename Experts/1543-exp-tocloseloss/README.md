# Exp_ToCloseLoss

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-02-27T13:19Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1543
- **Fichiers** : `exp_tocloseloss.mq5`, `tradealgorithms.mqh`

> The Expert Advisor to perform global Stop Loss on all open positions

## Description

The Expert Advisor to perform global Stop Loss on all open positions. It simply closes all positions, if current positions' losses increase the maximum fixed level in MaxLoss input parameter of the Expert Advisor.

When the condition of exceeding losses is performed on all open positions, the Expert Advisor saves the information about this fact into terminal global variable and only after that on the basis of this information exits all open positions.

Why so and not directly on the signal? The thing is that the process of closing positions requires several time and that is why it can be interrupted in real life due to any reason. In this situation the Expert Advisor closes positions in any situation by the fact of exceeding losses. As all positions are closed, terminal global variable will be deleted!
