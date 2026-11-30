# Trailing Activate

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2022-05-09T11:06Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39288
- **Fichiers** : `Trailing_Activate.mq5`

> Assistant - works on the current symbol, has the 'Trailing activate if profit is >=' parameter in the trailing parameters

## Description

### Assistant

For trailing, a new parameter ' **Trailing activate if profit is >=** ' is used - this is essentially a breakeven for trailing. Trailing activates only after the position reaches profit in ' **Trailing activate if profit is >=** ' Points.

![Trailing Activate](https://c.mql5.com/18/295/Trailing_Activate__1.png "trailing activate")

Pic. 1.Trailing Activate

The Expert Advisor works only on the current symbol, but has no restrictions on the Magic number. In this case, the adviser, when modifying a position, copies the Magic of this position.
