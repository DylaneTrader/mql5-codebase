# Fibo iSAR

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-19T17:01Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16851
- **Fichiers** : `Fibo_iSAR.mq5`

> The Expert Advisor uses Fibo levels and iSAR indicator - Parabolic Stop and Reverse system. Trading is performed using BuyLimit and SellLimit orders.

## Description

**Author of the idea** — [Yuri](/en/users/fortrader.ru "Yuri (fortrader.ru)"), **mq5 code author** — [barabashkakvn](/en/users/barabashkakvn).

The EA compares the current price location with the readings of the two indicators (SAR("**Step Fast\_SAR**","**Maximum Fast\_SAR**") and SAR("**Step Slow\_SAR**","**Maximum Slow\_SAR**")).

Buy signal:

![Fibo iSAR Buy](https://c.mql5.com/18/279/Fibo_iSAR_Buy__1.png "Fibo iSAR Buy")

Sell signal:

![Fibo iSAR Sell](https://c.mql5.com/18/279/Fibo_iSAR_Sell__1.png "Fibo iSAR Sell")

Pending order prices are calculated by Fibo levels "**Fibo Entrance Level**" and "**Fibo Profit Level**" in the **ScalpParabolicPattern**() code block.
