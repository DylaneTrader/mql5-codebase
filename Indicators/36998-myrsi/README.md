# MyRsi

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2021-11-02T17:26Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/36998
- **Fichiers** : `MyRsi.mq5`

> MyRsi - by John Ehlers

## Description

John Ehlers introduced a variation of rsi calculation (as a part of another indicator) that he decided to call MyRSi. Since it produces results different then the built in rsi, it seemed as logical step that we should have that indicator too. Kept the name, but again : that name is used by John Ehlers (not me)

Compared to built in rsi, there are some significant differences :

* it is ranging from -1 to 1 (hence zero cross can be used as a sort of signal)
* values are apart from different ranges) different than built in rsi and the signals (if we take level 50 as signals for built in rsi) are different

![](https://c.mql5.com/18/295/Capture_cb__12.png)

[![](https://c.mql5.com/18/295/Capture__25.png)](https://c.mql5.com/18/295/Capture__24.png "https://c.mql5.com/18/100/Capture__12.png")

**Recommendations:**

* you can use it as any other rsi
