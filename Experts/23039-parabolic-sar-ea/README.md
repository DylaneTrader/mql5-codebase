# Parabolic SAR EA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-11-20T12:48Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23039
- **Fichiers** : `Parabolic_SAR_EA.mq5`

> The Expert Advisor follows iSAR (Parabolic SAR) indicator.

## Description

**The author of the idea** - [Victor Lukashuck](/en/users/lukas1 "Victor Lukashuck (lukas1)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The EA uses iSAR (Parabolic SAR) indicator signals on the **Bar current** bar from the **Work timeframe**. The EA opens only one position at a time, therefore it is able to work both on hedging and netting accounts.

An open signal is also a signal to close an opposite position. If an opposite position is present, it is closed, and a new position is opened in a signal direction.

![Parabolic SAR EA](https://c.mql5.com/18/290/2018-11-02_13h36_15__1.png "Parabolic SAR EA")
