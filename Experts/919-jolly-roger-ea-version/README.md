# Jolly Roger EA Version

- **Catégorie** : Experts
- **Auteur** : [Andrey Kornishkin](https://www.mql5.com/en/users/am2)
- **Publié** : 2012-07-19T14:33Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/919
- **Fichiers** : `champion.mq5`

> Inspired by Pirat's Expert Advisor submitted to the Automated Trading Championship 2011.

## Description

**Real author:**

That is not the original version of Pirat's "[Jolly Roger](https://championship.mql5.com/2011/en/users/Pirat "https://championship.mql5.com/2011/en/users/Pirat")" Expert Advisor submitted to the Automated Trading Championship 2011. It represents only my vision of performing deals.

The Expert Advisor works using only [RSI](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/rsi "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/rsi") indicator, timeframe - М5. Lots 5-15. Trading is performed using the same parameters.

```
//--- external variables
input int TP        = 150;   // Take Profit
input int SL        = 50;    // Stop Loss
input int RSIPeriod = 14;    // RSI period
input int RSILevel  = 30;    // RSI level
```

![Fig. 1. Pirat's Expert Advisor trading results at the Automated Trading Championship 2011](https://c.mql5.com/18/257/En_Pirat_EA_ATC_2011__6.png "Fig. 1. Pirat's Expert Advisor trading results at the Automated Trading Championship 2011")

Fig. 1. Pirat's Expert Advisor trading results at the Automated Trading Championship 2011

![Fig. 2. Test results displayed on the period of the Automated Trading Championship 2008](https://c.mql5.com/18/257/Test_Result_2008__2.png "Fig. 2. Test results displayed on the period of the Automated Trading Championship 2008")

Fig. 2. Test results displayed on the period of the Automated Trading Championship 2008

![Fig. 3. Test results displayed on the period of the Automated Trading Championship 2010](https://c.mql5.com/18/257/Test_Result_2010__2.png "Fig. 3. Test results displayed on the period of the Automated Trading Championship 2010")

Fig. 3. Test results displayed on the period of the Automated Trading Championship 2010

![Fig. 4. Test results displayed on the period of the Automated Trading Championship 2011](https://c.mql5.com/18/257/Test_Result_2011__2.png "Fig. 4. Test results displayed on the period of the Automated Trading Championship 2011")

Fig. 4. Test results displayed on the period of the Automated Trading Championship 2011

**Note:**

* We recommend using this Expert Advisor only as a basis for developing your own strategy.
