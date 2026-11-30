# DeMarker gaining position volume

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2022-04-21T06:44Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39060
- **Fichiers** : `DeMarker_gaining_position_volume.mq5`

> One of the strategies for the 'DeMarker' indicator is a permanent set of positions

## Description

### Trading strategy

The main idea of this Expert Advisor: is it possible to open 'BUY' positions on each new bar while the 'DeMarker' indicator is below the 'DeM: Level DOWN' level (the 'SELL' positions while the 'DeMarker' indicator is above the 'DeM: Level UP' level). By default, the 'Positions: Only one' parameter is set to 'false' - so the EA can work in the "open a new position even if there are already positions in the market" mode.

Each new position is opened at the moment of the birth of a new bar, and there is no check whether the opening price is the best.

There is no Stop Loss, Take Profit, or Trailing in the Expert Advisor - positions are closed according to the opposite signal and only if after closing the positions there will be a profit greater than zero.

![DeMarker gaining position volume](https://c.mql5.com/18/295/DeMarker_gaining_position_volume__1.png "DeMarker gaining position volume")

Rice. 1. DeMarker gaining position volume

**An example of testing for all symbols**

![Settings](https://c.mql5.com/18/295/2022-04-20_19h47_13__1.png "Settings")

Rice 2. Settings

![Inputs](https://c.mql5.com/18/295/2022-04-20_19h47_49__1.png "Inputs")

Rice 3. Inputs

![Result](https://c.mql5.com/18/295/2022-04-20_19h48_03__1.png "Result")

Rice 4. Result

Now more about each group of parameters:

**Trading settings:**

> '**Working timeframe**' - working timeframe. The timeframe on which indicators are created and on which a new bar is searched.

**Position size management (lot calculation)**

> The lot can be either permanent ('**Money management**' set to '***Constant lot***' and set the lot size to '**The value for "Money management"**') and dynamic - in percent risk per trade ('**Money management**' set to '**Risk in percent for a deal**' and set the risk percentage in '**The value for "Money management"**'). You can also set a constant lot equal to the minimum lot - '**Money management**' set to '***Lots Min***'.

**Additional features:**

> Flag '**Positions: Only one**' set to '***true***' allows the EA to have no more than one position in the market. The flag '**Positions: Reverse**' is responsible for signal reversal. '**Print log**' prints an extended log of all operations.
