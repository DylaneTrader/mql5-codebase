# Night Flat Trade

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-18T10:31Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20815
- **Fichiers** : `Night_Flat_Trade.mq5`

> The EA works in the quietest hours (upon closing the American session and before opening the Asian session).

## Description

**Idea by**: [Leonid Basis](/en/users/basisforex "Leonid Basis (basisforex)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The EA is debugged to work with EURUSD and on H1 only in the quietest hours (upon closing the American session and before opening the Asian one).

### Input parameters

* **Take Profit** - Take Profit;
* **Trailing Stop** - trailing;
* **Trailing Step** - trailing step;
* **Difference Min** - the minimum difference between the highest and the lowest price (within the last three bars);
* **Difference Max** - the maximum difference between the highest and the lowest price (within the last three bars);
* **Open Hour** - opening hour;
* **Lots** - lot size (if you set the lot size above zero, then the Risk parameter must be set to zero);
* **Risk** - risk (if you set the risk above zero, then the Lots parameter must be set to zero);
* **magic number** - unique identifier for the EA.

![Night Flat Trade](https://c.mql5.com/18/284/Flat_001a__1.png "Night Flat Trade")
