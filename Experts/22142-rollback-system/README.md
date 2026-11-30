# Rollback system

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T18:38Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22142
- **Fichiers** : `Rollback_system.mq5`

> Defining the channel width for a previous day.

## Description

**The author of the idea** - [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

Defining the channel width (**Channel Open Close**) for a previous day. If the channel width is sufficient, then the amount of roll-back is determined (**Rollback** AND **Channel Rollback**). Drawing [OBJ\_RECTANGLE](/en/docs/constants/objectconstants/enum_object/obj_rectangle) objects.

The EA works on PERIOD\_H1 timeframe - this parameter is registered within the code and is not included into the inputs. Disabled work on Monday abd Friday. If there are no positions, and the last known time of the trading server is from 00:00 to 00:03 - then you can check the channel and the roll-back.

The channel width is calculated as a difference between Open of bar #24 and Close of bar #1.

If the position opening condition is met, the channel is displayed as the [OBJ\_RECTANGLE](/en/docs/constants/objectconstants/enum_object/obj_rectangle) object:

![Rollback system](https://c.mql5.com/18/287/Rollback_system_1__1.png "Rollback system")

![Rollback system](https://c.mql5.com/18/287/Rollback_system_2__1.png "Rollback system")
