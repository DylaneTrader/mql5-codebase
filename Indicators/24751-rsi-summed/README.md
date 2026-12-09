# RSI Summed

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-02-21T12:43Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24751
- **Fichiers** : `RSI_summed.mq5`

> RSI Summed

## Description

**Theory :**

> The theory of this indicator is simple :
>
> > It takes nnn RSI values specified by periods parameter and checks if all the nnn rsi values are above or bellow the required value. If they are above, it shows it as state up, if all are bellow the desired low level, it shows it as state down, otherwise it shows it as neutral state. One may argue that that state can be obtained by checking the slowest rsi only, but in some cases it is not so (it largely depends on the periods used) hence the indicator does it for all the specified RSI values
> >
> > Periods used can be specified as a list separated by ":". Default is 14;15;16;17;18;19;20;21

**Usage :**

> You can use the color change as signals
>
> ![](https://c.mql5.com/18/292/cb__33.png)
>
> [![](https://c.mql5.com/18/292/example__67.png)](https://c.mql5.com/18/292/example__66.png "https://c.mql5.com/18/81/example__32.png")

PS: example compared to the used RSIs

[![](https://c.mql5.com/18/292/example_2__3.png)](https://c.mql5.com/18/292/example_2__2.png "https://c.mql5.com/18/81/example_2.PNG")
