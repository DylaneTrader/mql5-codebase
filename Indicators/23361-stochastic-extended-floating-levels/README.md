# Stochastic extended - floating levels

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-23T22:02Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23361
- **Fichiers** : `Stochastic_extended_qflq.mq5`

> Stochastic extended - floating levels

## Description

**Theory :**

The built in stochastic allows the usage of only two price combinations. The "extended" version already included all the rest of the prices. This version is further extending the indicator : it is adding "floating levels".

**This version :**

Instead of using some fixed levels as a criteria for over-bought and oversold, now the indicator calculates "floating levels" which are adjusting itself to the changes of the stochastic. That, implicitly, make the stochastic adaptive, so in this case w can say that we have an adaptive extended stochastic

**Usage :**

You can use the color change as signals. Setting the upper and lower level to 50% would in effect simulate a sort of "zero line" crosses for stochastic - without having a real zero line

![](https://c.mql5.com/18/290/cb__55.png)
