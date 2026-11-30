# Two MA Other TimeFrame Correct Intersection

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2022-04-08T06:58Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/38914
- **Fichiers** : `MA_Other_TimeFrame_Correct.mq5`, `Two_MA_Other_TimeFrame_Correct_Intersection.mq5`

> Very simplified code: intersection of two custom indicators 'MA Other TimeFrame Correct'. There is no Stop Loss, Take Profit or Trailing.

## Description

### Trading strategy

This is a very simplified trading strategy based on two custom '[MA Other TimeFrame Correct](/ru/code/33974)' indicators. There is no Stop Loss, Take Profit, or Trailing in the Expert Advisor - therefore, closing occurs only with the opposite signal. Positions are opened only by a constant lot.

**Trading signals:**

Checking the intersection: comparing the values of the indicators on bar #1 and on bar #0.

![Two MA Other TimeFrame Correct Intersection](https://c.mql5.com/18/295/Two_MA_Other_TimeFrame_Correct_Intersection__1.png "Two MA Other TimeFrame Correct Intersection")

Rice. 1. Two MA Other TimeFrame Correct Intersection

**Position size management (lot calculation)**

> The lot can be only '***Constant lot***'.

**Additional features:**

> '**Print log**' prints an extended log of all operations.
