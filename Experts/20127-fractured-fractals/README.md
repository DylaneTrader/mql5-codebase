# Fractured Fractals

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-04-18T17:06Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20127
- **Fichiers** : `Fractured_Fractals.mq5`

> The Expert Advisor uses the Fractals indicator signals to place pending orders and trail the Stop Loss level of positions.

## Description

**The author of the idea**: [Scriptor](/en/users/scriptor "Scriptor (Scriptor)"), **the author of the MQL5 code**: [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor uses the iFractals indicator signals to place pending Buy Stop and Sell Stop orders and trail the Stop Loss levels of positions. A condition to place a Buy Stop order occurs when there are two upper fractals, of which the last formed one ("Up youngest") is higher than the previous fractal ("Up middle").

Stop Loss of a Buy Stop order is set at the latest lower fractal ("Down youngest"). Then, Stop Loss of a Buy position is trailed based on that "Down youngest" fractal.

![Fractured Fractals Buy Stop](https://c.mql5.com/18/283/Fractured_Fractals_BUY_STOP__1.png "Fractured Fractals Buy Stop")

Fig. 1. Conditions for Buy Stop

Conditions are opposite for Sell orders and Sell positions.

### Input Parameters

* **Maximum Risk in percentage** - maximum allowable risk;
* **Decrease factor** - lot reduction factor in case of losing trades;
* **Life time of the pending order (in hours)** - pending order life time in hours;
* **magic number** - unique identifier for the EA.

Testing results on M30 and H2:

![](https://c.mql5.com/18/283/2018-03-01_19h21_53__1.png)

![](https://c.mql5.com/18/283/2018-03-01_19h23_17__1.png)
