# ZigZagEvgeTrofi ver. 1

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-03-01T11:22Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19759
- **Fichiers** : `ZigZagEvgeTrofi_ver.mq5`

> A trading system based on the ZigZag indicator.

## Description

**The author of the idea**: [Evgeniy Trofimov](/en/users/evgetrofi "Evgeniy Trofimov (EvgeTrofi)"), **the mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

Works on a new bar. The nearest vertex of the ZigZag indicator is found:

* Vertex at the bar High means a signal to open BUY and to close all existing SELL positions.
* Vertex at the bar Low means a signal to open SELL and to close all existing BUY positions.

The **Signal reverse** parameter allows reversing signals.

### Input Parameters

* **Depth** - ZigZag indicator parameter;
* **Deviation** - ZigZag indicator parameter;
* **Backstep** - ZigZag indicator parameter;
* **Volume position** - the volume of a position to open;
* **Signal reverse** - the flag is responsible for reversing positions;
* **magic number** - Expert Advisor identifier.

Testing in the "Every Tick" tick generation mode.

EURUSD,M30 (**Signal reverse** == false):

![EURUSD,M30 (Signal reverse==false)](https://c.mql5.com/18/282/2018-01-13_13h56_07__1.png "EURUSD,M30 (Signal reverse==false)")

EURUSD,M30 (**Signal reverse** == true):

![EURUSD,M30 (Signal reverse==true)](https://c.mql5.com/18/282/2018-01-13_13h51_50__1.png "EURUSD,M30 (Signal reverse==true)")
