# Sound Alert Entry Out

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2017-05-29T14:17Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18082
- **Fichiers** : `Sound_Alert_Entry_Out.mq5`

> Plays a sound when position is closed.

## Description

When a position is closed (exit from the market, reversal or a close by operation), a sound is played.

A sound alert is selected from the standard terminal package:

![Sound Alert Entry Out](https://c.mql5.com/18/281/Sound_Alert_Entry_Out__1.png "Sound Alert Entry Out")

### version "1.002":

Added new parameter *notification* t send push-notifications to mobile terminals based on the MetaQuotes IDs specified in the options window, in its "[Notifications](https://www.metatrader5.com/en/terminal/help/startworking/settings#notifications "https://www.metatrader5.com/en/terminal/help/startworking/settings#notifications")" tab.

This option is disabled by default (false).

The format of notifications is approximately the following:

```
deal #127811212 sell 0.01 EURUSD, profit: 0.08 USD

```
