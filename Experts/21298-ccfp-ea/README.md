# CCFp EA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-07-13T15:53Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21298
- **Fichiers** : `CCFp_EA.mq5`, `CCFp.mq5`

> An Expert Advisor based on cluster indicator CCFp (Complex Common Frames percent)

## Description

**Idea by**: [Aleksey Filatkin](/en/users/lexandros "Aleksey Filatkin (lexandros)").

**MQL5 code by**: [barabashkakvn](/en/users/barabashkakvn).

An Expert Advisor based on cluster indicator [CCFp (Complex Common Frames percent)](/en/code/21212)

![CCFp indicator](https://c.mql5.com/18/285/CCFp_indicator__3.png "CCFp indicator")

Stop Loss, Take Profit, and Trailing levels in true points. For instance, parameter 500 means 0.00500 for a five-digit symbol and 0.0500 for a four-digit one.

Inputs

* **Lots** - volume of the position to be opened
* **Stop Loss** - stop loss
* **Take Profit** - take profit
* **Trailing Stop** - trailing
* **Trailing Step** - trailing step
* **Step** - step between the indicator values
* **Close opposite positions** - closing opposite positions
* **magic number** - unique identifier for the EA.

Default parameters for EURUSD,H1: In one case, parameter "Close opposite positions" is equal to true; in the other case, it is equal to false

![CCFp EA false](https://c.mql5.com/18/285/CCFp_EA_false__1.png "CCFp EA false")

![CCFp EA true](https://c.mql5.com/18/285/CCFp_EA_true__1.png "CCFp EA true")
