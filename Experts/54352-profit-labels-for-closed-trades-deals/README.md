# Profit labels for closed trades (deals)

- **Catégorie** : Experts
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2024-12-21T01:32Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/54352
- **Fichiers** : `Profit_Labels.mq5`

> Creating profit labels on deals (closed trades) which also show in the strategy tester

## Description

A simple demonstration to show how it's possible to code profit and loss labels for the most recently closed deals.

This EA will place dummy trades, so you can see how it looks in the strategy tester. The labels will only form on deals from now onwards (not on trade history).

I coded a solution using the Canvas library, and also the standard library. There are two inputs which can give you the option between using Canvas vs. using text and rectangle objects from the standard library. Feel free to improve upon the code if you think there's yet again a better solution.

Using canvas:

[![Profit labels in strategy tester](https://c.mql5.com/18/197/Profit_labels__3.png "Profit labels in strategy tester")](https://c.mql5.com/18/197/Profit_labels__2.png "https://c.mql5.com/18/157/Profit_labels.PNG")

Using standard objects:

[![](https://c.mql5.com/18/197/3329995657727__3.png)](https://c.mql5.com/18/197/3329995657727__2.png "https://c.mql5.com/18/157/3329995657727.png")
