# EveningStar

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2017-08-10T12:38Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18507
- **Fichiers** : `EveningStar.mq5`

> The EveningStar Expert Advisor trades the "Evening Star" pattern. Lot is calculated based on the risk value as a percentage of free margin.

## Description

The EveningStar Expert Advisor trades the "Evening Star" pattern. The below image shows an example of operation of the underlying indicator, while the EA does not draw anything on the chart.

![Indicator Evening Star](https://c.mql5.com/18/281/Indiactor_Evening_Star__3.png "Indicator Evening Star")

Lot is calculated based on the risk value as a percentage of free margin.

For more information about the "Evening Star" pattern please see the [EveningStar](/en/code/18500 "EveningStar") indicator code.

**Expert Advisor parameters:**

* ***Evening Star*** - the type of position to open (Buy or Sell)
* Take Profit (in pips)
* Stop Loss (in pips)
* ***Risk in percent for a deal*** - risk per trade as percent of free margin
* Shift in bars (from 1 to 255)
* Gap. true -> gap is taken into account
* Candle 2 type. true -> type of candle 2 is taken into account
* Candle sizes. true -> candle sizes is taken into account
* ***true -> close opposite positions*** - handling of opposite positions
* magic number

The EA only operates when a new bar appears.
