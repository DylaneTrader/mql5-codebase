# Trailing Activate Close All

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2022-05-11T08:34Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39308
- **Fichiers** : `Trailing_Activate_Close_All.mq5`

> Assistant - works on the current symbol, has the 'Trailing activate if profit is >=' parameter in the trailing parameters. Sets the initial Stop Loss and Take Profit. Closes all positions when target profit is reached

## Description

### Assistant

This assistant is designed to assist in manual trading. Works only on the current symbol, no restrictions on Magic number.

For trailing, a new parameter '**Trailing activate if profit is >=** ' is used - this is essentially a breakeven for trailing. Trailing activates only after the position reaches profit in '**Trailing activate if profit is >=** ' Points. If the position does not have Stop Loss and (or) Take Profit - the assistant will set the specified values (values that were specified in the input parameters). The assistant also monitors the target profit - when the target profit is reached, all positions will be closed.

![Trailing Activate Close All](https://c.mql5.com/18/295/Trailing_Activate_Close_All__1.png "Trailing Activate Close All")

Pic. 1.Trailing Activate Close All

The Expert Advisor works only on the current symbol, but has no restrictions on the Magic number. In this case, the adviser, when modifying a position, copies the Magic of this position.
