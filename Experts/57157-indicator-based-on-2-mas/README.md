# Indicator based on 2 MAs

- **Catégorie** : Experts
- **Auteur** : [Korollkov](https://www.mql5.com/en/users/korollkov)
- **Publié** : 2025-06-02T11:52Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/57157
- **Fichiers** : `atrTrader.mq5`

> Good afternoon everyone) First time posting my code!!!

## Description

Good day everyone)

First time posting my code on the forum!!!

The EA is based on 2 MA indicators. If they do not cross for a certain period and there is a pullback from the main movement, the first deal of 3 is opened. The other deals are opened when moving in our direction or against us by a step depending on ATR. After the set of all three deals when moving in our direction will work trailing. When moving against us, the EA closes below or above (depends on the type of deals) a number of deals at the distance of the grid step.

[![](https://c.mql5.com/18/160/1767520209161__1.png)](https://c.mql5.com/18/160/1767520209161.png "https://c.mql5.com/18/160/1767520209161.png")
