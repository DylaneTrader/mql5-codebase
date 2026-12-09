# Extending the Rectangle

- **Catégorie** : Indicators
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2022-04-10T06:37Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/38944
- **Fichiers** : `Extending_the_Rectangle.mq5`

> An indicator to monitor the appearance (or change) of a rectangle whose name starts with ...

## Description

### The idea of the indicator

Assistant indicator. As soon as a rectangle appears on the chart, the indicator draws two lines: along the upper and lower price of the rectangle.

The name of the rectangle must start with "**Watch for a rectangle whose name starts with ...**"

![Extending the Rectangle](https://c.mql5.com/18/295/2022-04-10_07h28_31__1.gif "Extending the Rectangle")

Rice. 1. Extending the Rectangle

ATTENTION: if the indicator is removed from the chart, it DOES NOT DELETE the created lines!
