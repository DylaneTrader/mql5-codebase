# Trailing Star

- **Catégorie** : Experts
- **Auteur** : [Vinh Pham Ngoc](https://www.mql5.com/en/users/vinhgalaxys2-gmail)
- **Publié** : 2022-02-15T09:05Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/38226
- **Fichiers** : `Trailing_Star_Point-v1_0.mq5`, `Trailing_Star_Price-v1_0.mq5`

> Set Trailing Stop only when profit

## Description

Default Trailing Stop allow you to take a safe way to trade by ensure that if there is a reverse fluctuation you will be guaranteed profit.

But sometime you want Trailing Stop to take effect when you have a good amount of profit.

Because I you set Trailing Stop too soon. Spread may give you a loss rather than profit.

And you don't have time to wait for a good oppotunity to set Trailing Stop.

This is where Trailing Star come in.

Trailing Star will activate Trailing Stop only meet below condition:

> 1) If you set Price entry: Trailing Stop will start at that Price

> 2) If you set Point entry: Trailing Stop will start at that changed Point

More free tools can be found at: [https://github.com/phamngocvinh/galaxy-trader](https://github.com/phamngocvinh/galaxy-trader "https://github.com/phamngocvinh/galaxy-trader")
