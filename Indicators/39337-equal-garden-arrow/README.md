# Equal garden Arrow

- **Catégorie** : Indicators
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2022-05-12T18:24Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39337
- **Fichiers** : `Equal_garden_Arrow.mq5`

> The indicator shows the position of two indicators (iMA and iStochastic)

## Description

### Description of the indicator:

Two indicator buffers ( [OBJ\_ARROW](/en/docs/constants/objectconstants/enum_object/obj_arrow) ):

1. if the 'Close' price is higher than the iMA indicator - assign the value '2', if it is lower - the value '-2'
2. if the 'main' line of the stochastic is less than 'Value Level #1' - assign the value '1', if the 'main' line of the stochastic is greater than 'Value Level #2' - assign the value '-1'

![Equal garden Arrow](https://c.mql5.com/18/295/Equal_garden_Arrow__1.png "Equal garden Arrow")

Pic. 1. Equal garden Arrow ((iMA and iStochastic added manually for visualization)
