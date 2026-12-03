# Opening and Сlosing on time

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2017-01-19T16:54Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16728
- **Fichiers** : `Opening_and_ilosing_on_time.mq5`

> Open and close at a certain time. A trade having a specified volume is opened at a specified symbol. Select position type: Buy or Sell.

## Description

The EA opens and closes positions at a specified time. Only HH:mm are considered in the inputs (time).

**Inputs:**

***opening time (only HH:mm are considered)*** — position open time

***closing time (only HH:mm are considered)*** — position close time

***symbol*** — traded symbol

***volume transaction*** — position volume

***true -> Buy, false -> Sell*** — if "true", only "Buy" positions are opened; if "false", only "Sell" ones

***magic number*** — EA's magic number.
