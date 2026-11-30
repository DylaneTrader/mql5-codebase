# Dynamic averaging

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2019-01-02T14:26Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23319
- **Fichiers** : `Dynamic_averaging.mq5`

> The EA implements averaging of positions. The average iStdDev is calculated in a sliding window.

## Description

**Idea by** - [bird0](/en/users/bird0 "bird0 (bird0)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The Expert Advisor uses the iStdDev indicator values from the sliding window over the "**Sliding window size**" days and calculates the average indicator value in this window. If the current iStdDev value is greater than the calculated average, it is a signal to prohibit trading.

If there is no prohibition, check the Stochastic indicator:

```
   if(stochastic[0]<25.0 && stochastic[1]-stochastic[2]>0.0)
      m_need_open_buy=true;
   if(stochastic[0]>75.0 && stochastic[1]-stochastic[2]<0.0)
      m_need_open_sell=true;
```

At the same time, the EA keeps track of the deals that were closed at a loss: as soon as such a losing trade is found, the EA increases the lot size for the next deal.

Positions are closed once the total profit becomes equal to or more than 'Minimum profit'.

ATTENTION: This is a high-risk strategy! After a seeming profit

![Dynamic averaging](https://c.mql5.com/18/290/2018-11-20_13h12_04__1.png "Dynamic averaging")

you can easily lose the entire deposit!
