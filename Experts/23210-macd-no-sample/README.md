# MACD No Sample

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2019-01-02T14:35Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23210
- **Fichiers** : `MACD_No_Sample.mq5`

> An Expert Advisor based on the iMA (Moving Average, MA) and iMACD (Moving Average Convergence/Divergence, MACD) indicators

## Description

**Idea** by [Leonid Basis](/en/users/basisforex "Leonid Basis (basisforex)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The Expert Advisor uses the iMA (Moving Average, MA) and iMACD (Moving Average Convergence/Divergence, MACD) indicators.

The MA indicator is used as the trend filter.

Lot can be fixed or dynamic (set in the  **Money management: Lot OR Risk** parameter). Parameter **The value for "Money management"** sets either lot value or risk percent.

Trailing stop is applied for open positions.

A position opening signal also serves as a signal to close an opposite position.

![MACD No Sample](https://c.mql5.com/18/290/2018-11-13_14h41_56__1.png "MACD No Sample")
