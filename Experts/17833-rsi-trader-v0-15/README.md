# RSI trader v0.15

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-22T16:31Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17833
- **Fichiers** : `RSI_trader_v0_15.mq5`

> Averaging of values (RSI) using MovingAverages.mqh. Two MA indicators.

## Description

**Author of the idea** — [John Smith](https://www.mql5.com/en/users/scriptor "John Smith (Scriptor)"), **author of the MQL5 code** — [barabashkakvn](https://www.mql5.com/en/users/barabashkakvn "https://www.mql5.com/en/users/barabashkakvn").

Using

#include <MovingAverages.mqh>

we average the array of values of the iRSI indicator.

We also get the values of two iMAs — the fast and the slow one.

The "Reverse" parameter is available in inputs. He is responsible for the position direction: if set to "true", the signal will be opposite.

Test example on AUDUSD:

![RSI trader v0.15](https://c.mql5.com/18/280/RSI_trader_v0_15__1.png "RSI trader v0.15")‌
