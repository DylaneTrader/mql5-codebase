# Symbol Filling Policy Determination

- **Catégorie** : Experts
- **Auteur** : [Manuel Gonzales](https://www.mql5.com/en/users/neverwolf)
- **Publié** : 2023-09-25T19:32Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/46578
- **Fichiers** : `FillingType.mq5`

> This function allows you to retrieve and return the filling policy of a symbol in MetaTrader 5. This is useful for making trading decisions based on the filling policy of a specific financial instrument.

## Description

Symbol Input (symbol): The function takes as input the symbol of a financial instrument for which the filling policy is to be determined.

1. Obtaining the Filling Policy Type (filling): The function uses SymbolInfoInteger to retrieve information about the filling policy for the provided symbol. This information is stored in a variable named filling as a numerical value.
2. Comparison of Filling Policies: Next, the numerical value (filling) is compared with predefined constants representing different filling policies, such as "Fill or Kill" (SYMBOL\_FILLING\_FOK), "Immediate or Cancel" (SYMBOL\_FILLING\_IOC), and "Return" (SYMBOL\_FILLING\_RETURN).
3. Returning the Filling Policy Type: The function determines the filling policy type based on the comparison. If it matches "Fill or Kill," it returns ORDER\_FILLING\_FOK. If it matches "Immediate or Cancel," it returns ORDER\_FILLING\_IOC. If it doesn't match either, it returns ORDER\_FILLING\_RETURN.

In summary, this function allows you to retrieve and return the filling policy of a symbol in MetaTrader 5. This is useful for making trading decisions based on the filling policy of a specific financial instrument.
