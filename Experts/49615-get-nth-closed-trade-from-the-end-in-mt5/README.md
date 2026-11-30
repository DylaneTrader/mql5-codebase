# Get Nth Closed Trade from the end in MT5

- **Catégorie** : Experts
- **Auteur** : [Biswarup Banerjee](https://www.mql5.com/en/users/biswait50)
- **Publié** : 2024-05-05T12:46Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/49615
- **Fichiers** : `Get_Last_Nth_Close_Trade.mq5`

> This EA will scan all the closed trades and then print the nth trade from the end

## Description

This particular expert advisor contains a very useful code which is often required by the developers. Most of the time , we need the last closed trade. But in this EA you can search a trade with any index.

By active trade ,I mean market orders not pending orders

if you pass 0 then it will fetch the most recent active trade

If you pass 1 then it will fetch the trade before that and so on.

We can filter  the trades based on symbol and magic number.
