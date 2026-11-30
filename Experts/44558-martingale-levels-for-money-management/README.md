# Martingale Levels For Money Management

- **Catégorie** : Experts
- **Auteur** : [ManiABLS](https://www.mql5.com/en/users/maniabls)
- **Publié** : 2023-05-23T16:19Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/44558
- **Fichiers** : `MartingaleEA-5_Levels.mq5`

> To use martingale money management when a position is in loss and price hits any of specific distances.

## Description

This EA is a money management algorithm for opening and closing positions and uses martingale with a "multiplier".

1. Run EA before opening any positions to get the best result.
2. Run "MartingaleEA-5Levels" on any chart.
3. "Martingale Mode" should be true.
4. Put the name of symbols e.g. EURUSD or GBPUSD.
5. Choose a martingale multiplier and put it in "Martingale Volume Multiplier" to multiply a number to the previous volume. For example if you put 2 in this field, and the first position's volume is 1 lot. another position will open with 2 lots volume and third position  will open with 4 lots.
6. This EA can open max 5 martingale positions so put a number between 1 to 5 in the field of "Number Of Martingale Trading).
7. In distances field (distance 1 to distance5), you should put pips or points between each positions to open.
8. In the field of "Close all  positions when total take profit is" , put a number like 100, and when all martingale positions reach $100, all open positions will be closed.
9. In the field of "Close all positions when total stop loss is" , put a number like -500, and when all martingale positions reach -$500, all open positions will be closed.

[![Martingale Levels](https://c.mql5.com/18/195/GBPUSDM15__5.png "Martingale Levels")](https://c.mql5.com/18/195/GBPUSDM15__4.png "https://c.mql5.com/18/147/GBPUSDM15__2.png")
