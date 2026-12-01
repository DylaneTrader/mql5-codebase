# Gaps

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-08-23T14:09Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21617
- **Fichiers** : `Gaps.mq5`

> The EA waits for a gap on a specified timeframe.

## Description

**The author of the idea**: [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

The EA opens positions having **Lots** volume. We can set stop loss and take profit. Trailing can be enabled for positions. It is recommended to launch the EA on M1.

When a new bar appears on a specified **Timeframe**, the EA checks if there has been a gap. If yes, it is compared with the **Gap** threshold value. After that, a position is opened depending on the gap direction.

On EURUSD, the highest profit was detected on M6:

![Gaps](https://c.mql5.com/18/286/Gaps__1.png "Gaps")
