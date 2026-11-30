# Indicator loader for strategy testing

- **Catégorie** : Experts
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2025-10-17T20:27Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/64995
- **Fichiers** : `Indicator_Loader.mq5`

> A system to test up to four indicators concurrently in the strategy tester

## Description

There's a frustrating limitation with the Indicator strategy tester option as it enables a visual backtest simulation for one indicator only.

The solution is to build a system for loading indicators and use the expert advisor strategy tester option with visual mode selected.

This system allows you to test up to four indicators at the same time, and the point is to see how one indicator might weigh up against another indicator in the strategy, and to visually see how the strategy is performing.

Four indicators that are native to the software are used as default inputs, and the software automatically understands these paths. You can test your own custom indicators, and also use custom paths.

[![Indicator loader](https://c.mql5.com/18/169/Indicator_Loader__1.png "Indicator loader")](https://c.mql5.com/18/169/Indicator_Loader.png "https://c.mql5.com/18/169/Indicator_Loader.png")
