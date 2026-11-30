# Secwenta

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-11-20T12:51Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22977
- **Fichiers** : `Secwenta.mq5`

> The Expert Advisor counts the number of bullish and bearish bars in a row.

## Description

The EA only operates when a new bar appears. It always keeps open no more than one open position - therefore it can work both on netting and hedging accounts.

The algorithm itself is very simple: wait for **Number of bull bars** or **Number of bear bars**in a row. It is expected that identical bars arriving in a row hint at the continuation of a trend.

BUY open signal is also SELL close one.

You can allow the EA to only BUY or only SELL. For example, only BUY trades are available and **Number of bull bars** is 2 and **Number of bear bars**is 1. In this case, a single incoming bearish bar is a signal to close a BUY position.

![Secwenta](https://c.mql5.com/18/289/Secwenta__1.png "Secwenta")
