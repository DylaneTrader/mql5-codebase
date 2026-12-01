# Locker

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-11-03T12:37Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19177
- **Fichiers** : `Locker.mq5`

> The EA lock positions.

## Description

**The author of the idea**: [Vitaliy](/en/users/vitalya_1983 "Vitaly (Vitalya_1983)"), **the mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor tries to take losing positions to profit. It locks positions.

It is important to configure minimum profit (the "Profit percentage" parameter) appropriate to your deposit and position volume ("Starting lot" and "Secondary lots" parameters).

```
input double   NeedProfit  = 0.001;          // Profit percentage
input double   StartLot    = 0.5;            // Starting lot
input double   StepLot     = 0.2;            // Secondary lots
input ushort   InpStep     = 5;              // Steps between Locking
input bool     InpHelpMe   = true;           // Help me
```
