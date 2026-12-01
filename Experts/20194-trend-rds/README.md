# Trend RDS

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-04-18T17:17Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20194
- **Fichiers** : `Trend_RDS.mq5`

> Trend detection based on the last three bars.

## Description

**The author of the idea**: [bobby](/en/users/funyoo "bobby (funyoo)"), **the MQ5 code author**: [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor determines the trend based on the last three formed bars.

The trader can set time, during which the EA will analyze the previous three bars before that time, and determine whether there is an uptrend or a downward. Based on this, the EA will open a position in the opposite direction or in the trend direction (in the reversed mode). It can be used for news trading.

![Trend RDS](https://c.mql5.com/18/283/Trend_RDS__1.png "Trend RDS")

Testing results on EURUSD, M30 in the "Every tick based on real ticks" mode:

![Trend RDS test real ticks](https://c.mql5.com/18/283/Trend_RDS_test_real_ticks__1.png "Trend RDS test real ticks")
