# Zero mean normalized nonlinear Kalman filter

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-01-07T12:37Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24032
- **Fichiers** : `Nonlinear_Kalman_filter_szm0.mq5`

> Zero mean normalized nonlinear Kalman filter

## Description

**Theory :**

Often we have a need of normalizing some values into known bounds in order to use them in the "oscillator" mode (when we can have a sort of a clear state for a "trend"). One of the possible ways to do that is by using the zero mean method. This version of nonlinear Kalman filter is using a sort of zero mean normalization to make an oscillator out of the filter

**Usage :**

You can use the color change as signal. There are two possible color change modes :

* color change on zero cross
* color change on slope change

![](https://c.mql5.com/18/291/cb__111.png)
