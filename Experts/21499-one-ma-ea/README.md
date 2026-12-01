# One MA EA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-08-23T13:17Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21499
- **Fichiers** : `One_MA_EA.mq5`

> The EA based on single iMA (Moving Average, MA) indicator signals.

## Description

**Author of the idea**: [Iurii Tokman](/en/users/satop "Iurii Tokman (satop)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

The EA trades by a single iMA (Moving Average, MA) indicator. All indicator parameters are included to the inputs. Operation is performed at each tick: as soon as a signal is received and there are no open positions in the direction of a signal, the signal can be executed.

### Position opening decision logic

Indicator data are taken from **Current Bar (get MA)**. Open, High and Low data are taken from **Current Bar (get OHLC)**. Conditions for being in the channel, where the upper border is calculated as "MA" plus **Ceiling of the channel** and the lower one is "MA" minus **Floor of the channel**.

### Levels

**Stop Loss** and **Take Profit** parameters can be disabled. To do this, set "0". Keep in mind that if **Stop Loss** is "0", we may receive frozen loss-making positions that are never closed by the EA.

Sample test on EURUSD M15:

![One MA EA](https://c.mql5.com/18/286/One_MA_EA__1.png "One MA EA")
