# Simple_Price_EA

- **Catégorie** : Experts
- **Auteur** : [MrBrooklin](https://www.mql5.com/en/users/mrbrooklin)
- **Publié** : 2025-12-23T13:41Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/48035
- **Fichiers** : `Simple_Price_EA.mq5`

> The simplest Expert Advisor that analyses the price movement on a given number of bars and opens a corresponding position.

## Description

The algorithm of the Expert Advisor is simple: the minimum and maximum price is searched for on the number of bars specified in the input parameters. As soon as one of the current Ask or Bid prices reaches these values, the corresponding position will be opened immediately. The Expert Advisor can open only one long or one short position. In the input parameters of the Expert Advisor there is only one setting - "Number of bars to analyse the price movement".
