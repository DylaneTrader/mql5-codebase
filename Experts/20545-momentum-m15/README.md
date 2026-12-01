# Momentum-M15

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T10:03Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20545
- **Fichiers** : `Momentum-M15.mq5`

> An Expert Advisor based on two indicators: iMAs (Moving Average, MA) and iMomentum (Momentum).

## Description

**Idea by**: [Sergey Deev](/en/users/work2it "Sergey Deev (work2it)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The EA trades on two indicators: iMA (Moving Average, MA) and iMomentum (Momentum). The EA also takes into consideration the Close prices of bar #1 and the Open prices of bar #0 at opening the positions, and the Close prices of bar #1 and the High prices of bar #0 and the Low prices of bar #0 at closing or trailing the positions.

The EA works at the moment of forming a new bar only, and allows holding only one position in the market.

In optimization, I recommend to use a genetic algorithm and the "1 minute OHLC" tick generation mode. An example of which parameters and within which timeframes can be searched in:

![Momentum-M15 Inputs](https://c.mql5.com/18/284/Momentum-M15_Inputs__1.png "Momentum-M15 Inputs")

Test on the USDJPY symbol, H1, with the parameters of their "Value" column (however, for better validation, this sing test was performed in the "Every tick based on reak ticks" tick generation mode).

![Momentum-M15 USDJPY H1](https://c.mql5.com/18/284/Momentum-M15_USDJPY_H1__1.png "Momentum-M15 USDJPY H1")
