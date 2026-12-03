# RabbitM2

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-08-10T12:53Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18663
- **Fichiers** : `RabbitM2.mq5`

> The EA uses the following indicators: CCI, fast and slow MA, Larry Williams' WPR.

## Description

**The author of the idea** is [Peter](/en/users/tootrue "Peter (tootrue)"), and **the author of the mq5 code** is [barabashkakvn](/en/users/barabashkakvn).

The trend is determined on the zero bar based on two Moving Averages (fast and slow). They also generate preliminary signals:

if fast MA < slow MA

```
//--- Buying AND Selling 
   if(ema_fast<ema_slow)
     {
...
      sell=true;
      buy=false;
     }
```

i.e. it a signal to open a SELL position;

if fast MA > slow MA

```
   if(ema_fast>ema_slow)
     {
...
      sell=false;
      buy=true;
     }
```

it is a signal to open a BUY position.

Signals are confirmed using the WPR indicator (on the zero or first bar) and by comparing the values of the CCI indicator to the "***CCI sell level***" or "***CCI buy level***".

Each profitable position is subject to the following check: Is its profit greater than the threshold value "***Positive profit in the deposit currency***"? If it is, the next position will be opened with the volume increased by "***Volume step***".

Testing results on EURUSD:

![RabbitM2 EURUSD M5](https://c.mql5.com/18/281/RabbitM2_EURUSD_M5__1.png "RabbitM2 EURUSD M5")

![RabbitM2 EURUSD M15](https://c.mql5.com/18/281/RabbitM2_EURUSD_M15__1.png "RabbitM2 EURUSD M15")

![RabbitM2 EURUSD H1](https://c.mql5.com/18/281/RabbitM2_EURUSD_H1__1.png "RabbitM2 EURUSD H1")
