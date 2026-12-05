# EQUILIBRIUM-2011

- **Catégorie** : Experts
- **Auteur** : [Ivan Ivanov](https://www.mql5.com/en/users/ivanbg)
- **Publié** : 2011-12-02T13:53Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/726
- **Fichiers** : `e04lc07-v4.mq5`, `eq3-06.mq5`

> Multicurrency "grider" with risk control (version for Automated Trading Championship 2011 and updated version).

## Description

Multicurrency "grider" with risk control.

E04LC07-v4 - [Automated Trading Championship 2011](https://championship.mql5.com/2011/en/users/IvanBG "https://championship.mql5.com/2011/en/users/IvanBG") version.

EQ3-06 - new version.

The code has comments.

Updates:

* Fixed an error when closing position;
* Added some features for optimization;
* Added "FreeTrade" mode - no restrictions (fixed % of margin used).

This Expert Advisor doesn't show the best result, but it can work a long time with profit. The better result can be achieved with many currency pairs. The lower values of TakeProfit lead to increase of the risk but shows better result.

At restart there is a problem (BestBallance becomes 0). If current loss<10%, it closes position (this value can be increased in OnInit() function).
