# New Concept: Trailing Take Profit

- **Catégorie** : Experts
- **Auteur** : [ManiABLS](https://www.mql5.com/en/users/maniabls)
- **Publié** : 2023-07-11T12:02Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/45379
- **Fichiers** : `TrailingTakeProfit.mq5`

> On contrast with Trailing Stop which a stop loss trails price until the price hits the stop loss and the position gets closed in profit, introducing Trailing Take Profit which take profit trails price when a position is in loss and ultimately the position gets closed with loss.

## Description

> On contrast with Trailing Stop which a stop loss trails price until the price hits the stop loss and the position gets closed in profit, introducing Trailing Take Profit which take profit trails price when a position is in loss and ultimately the position gets closed with a loss.
>
> For example, If a position is in loss and current price hits TrailingTPStart (e.g. TailingTPStart is 500 points, when price reach 500 points from open price and the position is in -500 points in loss), Take profit starts to trail price and TrailingTPDistance is the max distance of trailing take profit and price.
>
> I do not know it will help you or not, but this concept can be used in some EA without stop loss to lower loss in some points.
>
> 1. Run the TrailingTakeProfit EA.
> 2. If TrailingTP\_Mode is true, The EA will run.
> 3. Put the symbol name like, GBPUSD in the EA.
> 4. Set TrailingTPStart . Which is the points from current price that take profit starts to run and trail the price when a position is in loss.
> 5. Set TrailingTPDistance. Which is the maximum distance in points between take profit and current price.

 [![TrailingTakeProfit](https://c.mql5.com/18/195/GBPUSDM30__3.png "TrailingTakeProfit")](https://c.mql5.com/18/195/GBPUSDM30__2.png "https://c.mql5.com/18/147/GBPUSDM30.png")
