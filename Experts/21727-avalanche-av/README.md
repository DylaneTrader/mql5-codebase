# Avalanche AV

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-09-27T15:39Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21727
- **Fichiers** : `Avalanche_AV.mq5`

> One of the variations of the "Avalanche" strategy. Martingale is used.

## Description

**Idea by**: [Murad Ismayilov](/en/users/wmlab "Murad Ismayilov (wmlab)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

This Expert Advisor is one of the variations of the Avalanche EA.

ATTENTION: uses martingale!

### How it works

The trade direction is selected randomly based on the random number generator [MathRand](/en/docs/math/mathrand "MQL5 Reference → Math Functions → MathRand"): if the number is less than 16384, Buy is opened, otherwise Sell is opened. Trading begins with the volume of **Start Lots**. The **Stop Loss** and **Take Profit** parameters can be disabled by setting them to "0.0".

### Position volume calculation

**General principle**: if the last position was closed with a loss, the next volume will be increased **Volume expansion factor** times. Volume is calculated in OnTradeTransaction: [Types of trade transactions](/en/docs/constants/tradingconstants/enum_trade_transaction_type "MQL5 Reference → Constants, Enumerations and Structures → Trading Constants → Types of Transactions") and [Deal properties](/en/docs/constants/tradingconstants/dealproperties#enum_deal_entry "MQL5 Reference → Constants, Enumerations and Structures → Trading Constants → Deal properties") (market exit) are tracked.

**Notes**: the Expert Advisor tracks the maximum account balance value (the value is saved in the **m\_prev\_balance\_max** variable), and controls the 'not enough money' error when opening a position. The position volume is increased until the last position is closed with a profit, at the same time the current trading account balance must exceed **m\_prev\_balance\_max**. If the "not enough money" error is encountered (CheckVolume volume of the [CTrade](/en/docs/standardlibrary/tradeclasses/ctrade "MQL5 Reference → Standard Library → Trade Classes → CTrade") class), the calculated volume is reset to **Start Lots**.

Example of test charts in the "Every tick based on real ticks" mode:

![Avalanche AV test 1](https://c.mql5.com/18/286/Avalanche_AV_test_1__1.png "Avalanche AV test 1")

![Avalanche AV test 2](https://c.mql5.com/18/286/Avalanche_AV_test_2__1.png "Avalanche AV test 2")
