# Vlado

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-11-20T12:51Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22971
- **Fichiers** : `WPR_Custom.mq5`, `Vlado.mq5`

> The EA applies WPR Custom indicator.

## Description

**The author of the idea** - [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The EA applies [WPR Custom](/en/code/22972) custom indicator, which allows correct display of WPR levels (Value Level #1 and WPR: Value Level #2) during a visual test

![WPR Custom vs EA](https://c.mql5.com/18/289/WPR_Custom_vs_EA__2.png "WPR Custom vs EA")

The EA only operates when a new bar appears. The EA opens only one position at a time, therefore it is able to work both on hedging and netting accounts. BUY trading signals are formed when the indicator on the **Bar current** bar is below the **WPR: Value Level #2** level; SELL signals when the indicator on the **Bar current** bar is above the **WPR: Value Level #1** level.

BUY open signal is also SELL close one and vice versa.
