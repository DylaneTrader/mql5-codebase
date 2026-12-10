# Self Advance Decline line - with floating levels

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-12-30T18:43Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23947
- **Fichiers** : `Self_Advance_Decline_line_zflb.mq5`

> Self Advance Decline line - with floating levels

## Description

**Theory :**

Based on the description from here : [Advance-decline line](https://en.wikipedia.org/wiki/Advance%E2%80%93decline_line "https://en.wikipedia.org/wiki/Advance%E2%80%93decline_line") the indicator counts advances and declines of the symbol it is applied to (instead of counting some other instruments, and that is why the "self" in the name comes. Seems to be useful in the "self" form too. Also, since the color change on the slope change alone is not too reliable a signal, this version is adding floating levels to assess the trend (and signals). You can use color changes on :

> > * slope change
> > * outer (floating) levels cross
> > * middle (floating) level cross

**Usage :**

You can use color changes as signals

![](https://c.mql5.com/18/291/cb__97.png)

**PS:** the big picture" example

[![](https://c.mql5.com/18/291/example__51.png)](https://c.mql5.com/18/291/example__50.png "https://c.mql5.com/18/79/example__10.png")
