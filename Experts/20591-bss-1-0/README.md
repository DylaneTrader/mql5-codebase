# BSS 1_0

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T10:12Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20591
- **Fichiers** : `BSS_1_0.mq5`

> An Expert Advisor based on three iMA (Moving Average, MA) indicators.

## Description

**Idea by**: [BredSS](/en/users/bredss "BredSS (BredSS)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The EA works with three Moving Average indicators. These three indicators, i.e., the "First", the "Second", and the "Third", have ascending average periods: 5, 25, and 125, respectively. At the same time, the EA is protected by a security mechanism that monitors exactly this manner of averaging, i.e., the ascending one.

To get a signal, it is necessary that the indicators arrange one above another (or one under another). Which is most important, they must be at the minimum distance from each other: **Minimum distance between MA's**.

At the same time, the opening signals are formed as follows:

![BSS 1_0 signals](https://c.mql5.com/18/284/BSS_1_0_signals__1.png "BSS 1_0 signals")

You can also enable limits for the number of positions in the market (**Maximum quantity of positions**). For example, if you set the value of "1", then you can even run this EA on netting accounts. The volume of positions is set in the **Lots** parameter.

Testing on H1 from 2017.06.16 to 2018.04.25:

![BSS 1_0](https://c.mql5.com/18/284/BSS_1_0__1.png "BSS 1_0")

A single test for EURCAD on H1 from 2017.06.16 to 2018.04.25:

![BSS 1_0 EURCAD](https://c.mql5.com/18/284/BSS_1_0_EURCAD__1.png "BSS 1_0 EURCAD")
