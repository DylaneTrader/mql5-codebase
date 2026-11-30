# EA Frame

- **Catégorie** : Experts
- **Auteur** : [Si Jun Tan](https://www.mql5.com/en/users/qingpingzhimo)
- **Publié** : 2023-03-24T07:30Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/43441
- **Fichiers** : `500.mq5`, `BaseFrame.mqh`

> Official example involve complex wrapper classes, Here is a simple one

## Description

Include file contains moving average group, a moving average group with 6 moving averages in PERIOD\_W1, and a moving average group with 6 moving averages in PERIOD\_CURRENT.

MA group is several different period MA lines in an array, yeah, double dimensional array. There is a very useful function call MA\_Direction, which tell you whether the MA group goes with the same direction  in  controllable bars. The performance is very good. give me 5 stars, please!  

With object-oriented programming, it is easy to integrate multiple strategies, one object for one strategy .

Of course, there must be the most basic order management, it according to the order's comment to manage each order, so that different strategy could integrate.

Beside, keep an eye on my signal!
