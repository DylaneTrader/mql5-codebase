# WOC.0.1.2

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-26T09:34Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17162
- **Fichiers** : `WOC_0_1_2.mq5`

> The Expert Advisor searches for movements without rollbacks (analysis of ticks).

## Description

**Author of the idea** — [Alexander](/en/users/brunopyatigorsk "Alexander (brunopyatigorsk)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn). 

Search for movements without rollbacks (analysis of ticks).

Idea of the algorithm: search for the moment when the price consistently increases/decreases for multiple ticks in a row ("" parameter) without rollbacks. It is compared with the price.

m\_symbol.Ask()
